package robot_shop

import (
	gsl "greymatter.io/gsl/spec/v1"
	"robot-shop.module/greymatter:globals"
)

user: gsl.#Service & {
	context: user.#NewContext & globals

	name:            "user"
	display_name:    "Robot Shop User"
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
		"user": {
			gsl.#HTTPListener
			gsl.#SpireListener & {
				#context: context.SpireContext
				#subjects: ["robot-shop-payment", "robot-shop-web"]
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
		"redis": {
			gsl.#TCPListener

			port: 6379

			upstream: {
				gsl.#Upstream
				gsl.#SpireUpstream & {
					#context: context.SpireContext
					#subjects: ["robot-shop-redis"]
				}

				name:            "redis"
				namespace:       "robot-shop"
				target_listener: "redis"
			}
		}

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

exports: "user": user
