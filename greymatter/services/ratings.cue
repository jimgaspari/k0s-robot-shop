package robot_shop

import (
	gsl "greymatter.io/gsl/spec/v1"
	"robot-shop.module/greymatter:globals"
)

ratings: gsl.#Service & {
	context: ratings.#NewContext & globals

	name:            "ratings"
	display_name:    "Robot Shop Ratings"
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
		"ratings": {
			gsl.#HTTPListener
			gsl.#SpireListener & {
				#context: context.SpireContext
				#subjects: ["robot-shop-web"]
			}

			routes: {
				"/": {
					upstreams: {
						"127.0.0.1:80": {
							gsl.#Upstream

							instances: [
								{
									host: "127.0.0.1"
									port: 80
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
		"catalogue": {
			gsl.#AutoEgressListener

			custom_headers: [
				{
					key:   "x-forwarded-proto"
					value: "https"
				},
			]

			domains: [
				"catalogue:8080",
			]

			routes: {
				"/product/": {
					prefix_rewrite: "/product/"

					upstreams: {
						"catalogue": {
							gsl.#Upstream
							gsl.#SpireUpstream & {
								#context: context.SpireContext
								#subjects: ["robot-shop-catalogue"]
							}

							namespace:       "robot-shop"
							target_listener: "catalogue"
						}
					}
				}
			}
		}

		"mysql": {
			gsl.#TCPListener

			port: 3306

			upstream: {
				gsl.#Upstream
				gsl.#SpireUpstream & {
					#context: context.SpireContext
					#subjects: ["robot-shop-mysql"]
				}

				name:            "mysql"
				namespace:       "robot-shop"
				target_listener: "mysql"
			}
		}
	}
}

exports: "ratings": ratings
