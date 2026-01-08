package golang

// Greymatter Audits Filter Configuration
#AuditsConfig: {
	// Required: topic for audit events
	topic: string

	// Payload emission configuration
	payloadEmission?: {
		emitFullPayload?: bool
		base64Encode?:    bool
		maxBufferSize?:   string
	}

	// File emitter configuration (optional)
	// If not specified, defaults to stdout
	fileName?: string

	// OpenSearch emitter configuration (optional)
	opensearch?: {
		index: string
		servers: [...string]
		username: string
		password: string
	}
}

#GreymatterAuditsFilter: #EnvoyGolangConfig & {
	// Override with audits values
	library_id:   "greymatter.audits"
	library_path: "/opt/greymatter/bin/go_filters/audits.so"
	plugin_name:  "greymatter.audits"

	// Plugin-specific configuration
	plugin_config: {
		"@type": "type.googleapis.com/xds.type.v3.TypedStruct"
		value:   #AuditsConfig
	}
}
