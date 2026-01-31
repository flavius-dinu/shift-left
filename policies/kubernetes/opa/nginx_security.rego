package kubernetes.nginx_security

import rego.v1

# Helper to get all resources of a specific kind
get_resources(kind) := resources if {
	resources := [resource |
		resource := input[_]
		resource.kind == kind
	]
}

# POLICY: Containers must not use 'latest' tag
deny contains msg if {
	some deployment in get_resources("Deployment")
	some container in deployment.spec.template.spec.containers
	endswith(container.image, ":latest")
	msg := sprintf(
		"Deployment '%s' container '%s' uses 'latest' tag. Use specific version tags for reproducibility and security.",
		[deployment.metadata.name, container.name],
	)
}

deny contains msg if {
	some deployment in get_resources("Deployment")
	some container in deployment.spec.template.spec.containers
	not contains(container.image, ":")
	msg := sprintf(
		"Deployment '%s' container '%s' has no tag specified (defaults to latest). Use specific version tags.",
		[deployment.metadata.name, container.name],
	)
}

# POLICY: Containers must not run as root
deny contains msg if {
	some deployment in get_resources("Deployment")
	some container in deployment.spec.template.spec.containers
	not container.securityContext.runAsNonRoot
	msg := sprintf(
		"Deployment '%s' container '%s' does not specify runAsNonRoot. Containers should not run as root.",
		[deployment.metadata.name, container.name],
	)
}

# POLICY: Pods should have security context
deny contains msg if {
	some deployment in get_resources("Deployment")
	not deployment.spec.template.spec.securityContext
	msg := sprintf(
		"Deployment '%s' does not define a pod securityContext. Set runAsNonRoot, runAsUser, and fsGroup.",
		[deployment.metadata.name],
	)
}

# POLICY: Containers must define resource limits
deny contains msg if {
	some deployment in get_resources("Deployment")
	some container in deployment.spec.template.spec.containers
	not container.resources.limits
	msg := sprintf(
		"Deployment '%s' container '%s' does not define resource limits. Set CPU and memory limits to prevent resource exhaustion.",
		[deployment.metadata.name, container.name],
	)
}

# POLICY: Containers must define resource requests
warn contains msg if {
	some deployment in get_resources("Deployment")
	some container in deployment.spec.template.spec.containers
	not container.resources.requests
	msg := sprintf(
		"Deployment '%s' container '%s' does not define resource requests. Define requests for better scheduling.",
		[deployment.metadata.name, container.name],
	)
}

# POLICY: Containers should have readiness probes
warn contains msg if {
	some deployment in get_resources("Deployment")
	some container in deployment.spec.template.spec.containers
	not container.readinessProbe
	msg := sprintf(
		"Deployment '%s' container '%s' does not have a readinessProbe. Add probes for better reliability.",
		[deployment.metadata.name, container.name],
	)
}

# POLICY: Containers should have liveness probes
warn contains msg if {
	some deployment in get_resources("Deployment")
	some container in deployment.spec.template.spec.containers
	not container.livenessProbe
	msg := sprintf(
		"Deployment '%s' container '%s' does not have a livenessProbe. Add probes for automatic recovery.",
		[deployment.metadata.name, container.name],
	)
}

# POLICY: ConfigMaps should not contain sensitive data
deny contains msg if {
	some cm in get_resources("ConfigMap")
	some key, value in cm.data
	contains(lower(value), "password")
	msg := sprintf(
		"ConfigMap '%s' contains potential password in key '%s'. Use Secrets for sensitive data.",
		[cm.metadata.name, key],
	)
}

deny contains msg if {
	some cm in get_resources("ConfigMap")
	some key, value in cm.data
	sensitive_patterns := ["api_key", "apikey"]
	some pattern in sensitive_patterns
	contains(lower(value), pattern)
	msg := sprintf(
		"ConfigMap '%s' contains potential API key in key '%s'. Use Secrets for sensitive data.",
		[cm.metadata.name, key],
	)
}

# POLICY: Services should not use LoadBalancer type without proper justification
warn contains msg if {
	some svc in get_resources("Service")
	svc.spec.type == "LoadBalancer"
	msg := sprintf(
		"Service '%s' uses type LoadBalancer, exposing to internet. Consider using ClusterIP with Ingress instead.",
		[svc.metadata.name],
	)
}

# POLICY: RBAC roles should not have wildcard permissions
deny contains msg if {
	some role in get_resources("Role")
	some rule in role.rules
	"*" in rule.apiGroups
	msg := sprintf(
		"Role '%s' has wildcard apiGroups ('*'). Use specific API groups for least privilege.",
		[role.metadata.name],
	)
}

deny contains msg if {
	some role in get_resources("Role")
	some rule in role.rules
	"*" in rule.resources
	msg := sprintf(
		"Role '%s' has wildcard resources ('*'). Use specific resources for least privilege.",
		[role.metadata.name],
	)
}

deny contains msg if {
	some role in get_resources("Role")
	some rule in role.rules
	"*" in rule.verbs
	msg := sprintf(
		"Role '%s' has wildcard verbs ('*'). Use specific verbs (get, list, etc.) for least privilege.",
		[role.metadata.name],
	)
}

# POLICY: Avoid using default service account
warn contains msg if {
	some rb in get_resources("RoleBinding")
	some subject in rb.subjects
	subject.kind == "ServiceAccount"
	subject.name == "default"
	msg := sprintf(
		"RoleBinding '%s' uses default service account. Create dedicated service accounts for applications.",
		[rb.metadata.name],
	)
}

# POLICY: Deployments should disable automountServiceAccountToken if not needed
warn contains msg if {
	some deployment in get_resources("Deployment")
	not deployment.spec.template.spec.automountServiceAccountToken == false
	not deployment.spec.template.spec.serviceAccountName
	msg := sprintf(
		"Deployment '%s' does not set automountServiceAccountToken to false and has no custom service account. Consider disabling if not needed.",
		[deployment.metadata.name],
	)
}

# POLICY: NetworkPolicy should not allow all traffic
deny contains msg if {
	some np in get_resources("NetworkPolicy")
	some ingress in np.spec.ingress
	count(ingress) == 0
	msg := sprintf(
		"NetworkPolicy '%s' has empty ingress rule, allowing all traffic. Define specific ingress rules.",
		[np.metadata.name],
	)
}

deny contains msg if {
	some np in get_resources("NetworkPolicy")
	some egress in np.spec.egress
	count(egress) == 0
	msg := sprintf(
		"NetworkPolicy '%s' has empty egress rule, allowing all traffic. Define specific egress rules.",
		[np.metadata.name],
	)
}

# POLICY: Privileged containers are not allowed
deny contains msg if {
	some deployment in get_resources("Deployment")
	some container in deployment.spec.template.spec.containers
	container.securityContext.privileged == true
	msg := sprintf(
		"Deployment '%s' container '%s' runs in privileged mode. Privileged containers pose security risks.",
		[deployment.metadata.name, container.name],
	)
}

# POLICY: Host network should not be used
deny contains msg if {
	some deployment in get_resources("Deployment")
	deployment.spec.template.spec.hostNetwork == true
	msg := sprintf(
		"Deployment '%s' uses hostNetwork. Avoid using host network for security isolation.",
		[deployment.metadata.name],
	)
}

# POLICY: Host PID should not be used
deny contains msg if {
	some deployment in get_resources("Deployment")
	deployment.spec.template.spec.hostPID == true
	msg := sprintf(
		"Deployment '%s' uses hostPID. Avoid using host PID namespace for security isolation.",
		[deployment.metadata.name],
	)
}

# POLICY: Host IPC should not be used
deny contains msg if {
	some deployment in get_resources("Deployment")
	deployment.spec.template.spec.hostIPC == true
	msg := sprintf(
		"Deployment '%s' uses hostIPC. Avoid using host IPC namespace for security isolation.",
		[deployment.metadata.name],
	)
}
