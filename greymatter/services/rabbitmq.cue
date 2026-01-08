package robot_shop

import (
	gsl "greymatter.io/gsl/spec/v1"
	"robot-shop.module/greymatter:globals"
)

rabbitmq: gsl.#Service & {
	context: rabbitmq.#NewContext & globals

	name:            "rabbitmq"
	display_name:    "Robot Shop Rabbitmq"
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
		"rabbitmq": {
			gsl.#TCPListener
			gsl.#SpireListener & {
				#context: context.SpireContext
				#subjects: ["robot-shop-payment"]
			}

			upstream: {
				gsl.#Upstream

				name: "127.0.0.1:5672"

				instances: [
					{
						host: "127.0.0.1"
						port: 5672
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

exports: "rabbitmq": rabbitmq
