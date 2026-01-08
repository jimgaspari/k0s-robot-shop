package v1

#Project: {
	tcm: #GreymatterService
	epo: #GreymatterService
	spo: #GreymatterService
}

#ContainerSpec: {
	// Optional resource quota settings for containers.
	// Each replica will have these resource values applied.
	resources?: #ResourceQuotas
}

#GreymatterService: {
	log_level: string | *"info"
	replicas:  int | *1
	containers?: [ContainerName=string]: #ContainerSpec
}
