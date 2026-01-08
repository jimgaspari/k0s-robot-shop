package robot_shop

import (
	gsl "greymatter.io/gsl/spec/v1"
	"robot-shop.module/greymatter:globals"
)

mongodb: gsl.#Service & {
	context: mongodb.#NewContext & globals

	name:            "mongodb"
	display_name:    "Robot Shop Mongodb"
	version:         "v1.0.0"
	description:     "No description"
	business_impact: "low"
	owner:           "robot-shop"
	capability:      ""
	api_endpoint:    ""

	resources: gsl.#ResourceQuotas & {
		requests: {
			cpu:    "100m"
			memory: "128Mi"
		}
		limits: {
			cpu:    "200m"
			memory: "200Mi"
		}
	}

	ingress: {
		"mongodb": {
			gsl.#TCPListener
			gsl.#SpireListener & {
				#context: context.SpireContext
				#subjects: ["robot-shop-catalogue", "robot-shop-user"]
			}

			upstream: {
				gsl.#Upstream

				name: "127.0.0.1:27017"

				instances: [
					{
						host: "127.0.0.1"
						port: 27017
					},
				]
			}
		}

		"service-info": gsl.#ServiceInfo & {
			gsl.#SpireListener & {
				#context: context.SpireContext
				#subjects: ["prometheus"]
			}
		}
	}
}

exports: "mongodb": mongodb
