package robot_shop

import (
	gsl "greymatter.io/gsl/spec/v1"
	"robot-shop.module/greymatter:globals"
)

catalogue: gsl.#Service & {
	context: catalogue.#NewContext & globals

	name:            "catalogue"
	display_name:    "Robot Shop Catalogue"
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
		"catalogue": {
			gsl.#HTTPListener
			gsl.#SpireListener & {
				#context: context.SpireContext
				#subjects: ["robot-shop-cart", "robot-shop-ratings", "robot-shop-web"]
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

	egress: {
		"mongodb": {
			gsl.#TCPListener

			port: 27017

			upstream: {
				gsl.#Upstream
				gsl.#SpireUpstream & {
					#context: context.SpireContext
					#subjects: ["robot-shop-mongodb"]
				}

				name:            "mongodb"
				namespace:       "robot-shop"
				target_listener: "mongodb"
			}
		}
	}
}

exports: "catalogue": catalogue
