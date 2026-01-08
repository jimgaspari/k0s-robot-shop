package robot_shop

import (
	gsl "greymatter.io/gsl/spec/v1"
	"robot-shop.module/greymatter:globals"
)

shipping: gsl.#Service & {
	context: shipping.#NewContext & globals

	name:            "shipping"
	display_name:    "Robot Shop Shipping"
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
		"shipping": {
			gsl.#HTTPListener
			gsl.#SpireListener & {
				#context: context.SpireContext
				#subjects: []
			}

			routes: {
				"/": {
					upstreams: {
						"127.0.0.1:8080": {
							gsl.#Upstream

							instances: [
								{
									host: "127.0.0.1"
									port: 8080
								},
							]
						}
					}
				}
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

exports: "shipping": shipping
