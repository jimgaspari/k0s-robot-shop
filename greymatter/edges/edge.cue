package robot_shop

import (
	gsl "greymatter.io/gsl/spec/v1"
	"robot-shop.module/greymatter:globals"
)

edge: gsl.#Edge & {
	context: edge.#NewContext & globals

	name:            "edge"
	display_name:    "Robot Shop Edge"
	version:         "v2.3.0"
	description:     "No description"
	business_impact: "high"
	owner:           "robot-shop"
	capability:      ""
	api_endpoint:    ""

	resources: gsl.#ResourceQuotas & {
		requests: {
			cpu:    "100m"
			memory: "128Mi"
		}
		limits: {
			cpu:    "300m"
			memory: "1000Mi"
		}
	}

	gateways: [
		gsl.#LoadBalancer & {
			targetListeners: [
				{name: "edge", exposedPort: 443},
			]
		},
	]

	ingress: {
		"edge": {
			gsl.#HTTPListener
			gsl.#TLSListener

			filters: [
				gsl.#DefaultWaf,
			]
		}

		"service-info": gsl.#ServiceInfo & {
			gsl.#SpireListener & {
				#context: context.SpireContext
				#subjects: ["prometheus"]
			}
		}
	}
}

exports: "edge": edge
