package terraform.ec2_security

import rego.v1

# Helper function to get all resources of a specific type
get_resources(resource_type) := resources if {
	resources := [resource |
		resource := input.resource_changes[_]
		resource.type == resource_type
	]
}

# POLICY: EC2 instances must have encrypted root volumes
deny contains msg if {
	some instance in get_resources("aws_instance")
	instance.change.after.root_block_device[_].encrypted == false
	msg := sprintf(
		"EC2 instance '%s' has unencrypted root volume. All EBS volumes must be encrypted.",
		[instance.address],
	)
}

# POLICY: EC2 instances must use IMDSv2 (metadata v2)
deny contains msg if {
	some instance in get_resources("aws_instance")
	instance.change.after.metadata_options[_].http_tokens == "optional"
	msg := sprintf(
		"EC2 instance '%s' allows IMDSv1. Configure http_tokens to 'required' to enforce IMDSv2.",
		[instance.address],
	)
}

# POLICY: EC2 instances should have detailed monitoring enabled
warn contains msg if {
	some instance in get_resources("aws_instance")
	instance.change.after.monitoring == false
	msg := sprintf(
		"EC2 instance '%s' does not have detailed monitoring enabled. Consider enabling for better observability.",
		[instance.address],
	)
}

# POLICY: Security groups must not allow SSH from 0.0.0.0/0
deny contains msg if {
	some sg in get_resources("aws_security_group")
	some ingress in sg.change.after.ingress
	ingress.from_port == 22
	ingress.to_port == 22
	"0.0.0.0/0" in ingress.cidr_blocks
	msg := sprintf(
		"Security group '%s' allows SSH (port 22) from 0.0.0.0/0. Restrict SSH access to specific IP ranges.",
		[sg.address],
	)
}

# POLICY: Security groups must not allow RDP from 0.0.0.0/0
deny contains msg if {
	some sg in get_resources("aws_security_group")
	some ingress in sg.change.after.ingress
	ingress.from_port == 3389
	ingress.to_port == 3389
	"0.0.0.0/0" in ingress.cidr_blocks
	msg := sprintf(
		"Security group '%s' allows RDP (port 3389) from 0.0.0.0/0. Restrict RDP access to specific IP ranges.",
		[sg.address],
	)
}

# POLICY: S3 buckets must block public access
deny contains msg if {
	some pab in get_resources("aws_s3_bucket_public_access_block")
	pab.change.after.block_public_acls == false
	msg := sprintf(
		"S3 bucket public access block '%s' has block_public_acls set to false. Enable to prevent public access.",
		[pab.address],
	)
}

deny contains msg if {
	some pab in get_resources("aws_s3_bucket_public_access_block")
	pab.change.after.block_public_policy == false
	msg := sprintf(
		"S3 bucket public access block '%s' has block_public_policy set to false. Enable to prevent public access.",
		[pab.address],
	)
}

deny contains msg if {
	some pab in get_resources("aws_s3_bucket_public_access_block")
	pab.change.after.ignore_public_acls == false
	msg := sprintf(
		"S3 bucket public access block '%s' has ignore_public_acls set to false. Enable to prevent public access.",
		[pab.address],
	)
}

deny contains msg if {
	some pab in get_resources("aws_s3_bucket_public_access_block")
	pab.change.after.restrict_public_buckets == false
	msg := sprintf(
		"S3 bucket public access block '%s' has restrict_public_buckets set to false. Enable to prevent public access.",
		[pab.address],
	)
}

# POLICY: S3 buckets should use KMS encryption
warn contains msg if {
	some sse in get_resources("aws_s3_bucket_server_side_encryption_configuration")
	some rule in sse.change.after.rule
	rule.apply_server_side_encryption_by_default.sse_algorithm == "AES256"
	msg := sprintf(
		"S3 bucket encryption '%s' uses AES256 instead of aws:kms. Consider using KMS for better key management.",
		[sse.address],
	)
}

# POLICY: Check for hardcoded secrets in user_data
deny contains msg if {
	some instance in get_resources("aws_instance")
	user_data := instance.change.after.user_data
	contains(user_data, "PASSWORD")
	msg := sprintf(
		"EC2 instance '%s' may contain hardcoded secrets in user_data (found 'PASSWORD'). Use AWS Secrets Manager or Parameter Store instead.",
		[instance.address],
	)
}

deny contains msg if {
	some instance in get_resources("aws_instance")
	user_data := instance.change.after.user_data
	contains(user_data, "API_KEY")
	msg := sprintf(
		"EC2 instance '%s' may contain hardcoded secrets in user_data (found 'API_KEY'). Use AWS Secrets Manager or Parameter Store instead.",
		[instance.address],
	)
}

# POLICY: S3 buckets should have versioning enabled
# Note: This checks for the absence of versioning configuration
warn contains msg if {
	some bucket in get_resources("aws_s3_bucket")
	bucket_id := bucket.change.after.id

	# Check if there's no corresponding versioning resource
	not has_versioning(bucket_id)
	msg := sprintf(
		"S3 bucket '%s' does not have versioning enabled. Enable versioning for better data protection.",
		[bucket.address],
	)
}

# Helper to check if bucket has versioning (this is a simplified check)
has_versioning(bucket_id) if {
	some version in get_resources("aws_s3_bucket_versioning")
	version.change.after.bucket == bucket_id
}
