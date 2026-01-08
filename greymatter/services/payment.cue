package robot_shop

import (
	gsl "greymatter.io/gsl/spec/v1"
	"robot-shop.module/greymatter:globals"
)

payment: gsl.#Service & {
	context: payment.#NewContext & globals

	name:            "payment"
	display_name:    "Robot Shop Payment"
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
		"payment": {
			gsl.#HTTPListener
			gsl.#SpireListener & {
				#context: context.SpireContext
				#subjects: ["robot-shop-web"]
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
		"services": {
			gsl.#AutoEgressListener

			custom_headers: [
				{
					key:   "x-forwarded-proto"
					value: "https"
				},
			]

			domains: [
				"cart:8080",
				"user:8080",
			]

			routes: {
				"/cart/": {
					prefix_rewrite: "/cart/"

					upstreams: {
						"cart": {
							gsl.#Upstream
							gsl.#SpireUpstream & {
								#context: context.SpireContext
								#subjects: ["robot-shop-cart"]
							}

							namespace:       "robot-shop"
							target_listener: "cart"
						}
					}
				}

				"/check/": {
					prefix_rewrite: "/check/"

					upstreams: {
						"user": {
							gsl.#Upstream
							gsl.#SpireUpstream & {
								#context: context.SpireContext
								#subjects: ["robot-shop-user"]
							}

							namespace:       "robot-shop"
							target_listener: "user"
						}
					}
				}

				"/order/": {
					prefix_rewrite: "/order/"

					upstreams: {
						"user": {
							gsl.#Upstream
							gsl.#SpireUpstream & {
								#context: context.SpireContext
								#subjects: ["robot-shop-user"]
							}

							namespace:       "robot-shop"
							target_listener: "user"
						}
					}
				}
			}
		}

		"rabbitmq": {
			gsl.#TCPListener

			port: 5672

			upstream: {
				gsl.#Upstream
				gsl.#SpireUpstream & {
					#context: context.SpireContext
					#subjects: ["robot-shop-rabbitmq"]
				}

				name:            "rabbitmq"
				namespace:       "robot-shop"
				target_listener: "rabbitmq"
			}
		}
	}
}

exports: "payment": payment
