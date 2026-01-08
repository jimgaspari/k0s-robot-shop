package robot_shop

import (
	gsl "greymatter.io/gsl/spec/v1"
	"robot-shop.module/greymatter:globals"
)

web: gsl.#Service & {
	context: web.#NewContext & globals

	name:            "web"
	display_name:    "Robot Shop Web"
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
		"web": {
			gsl.#HTTPListener
			gsl.#SpireListener & {
				#context: context.SpireContext
				#subjects: ["robot-shop-edge"]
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

	edge: {
		edge_name: "edge"
		routes: {
			"/": {
				prefix_rewrite: "/"

				upstreams: {
					"web": {
						gsl.#Upstream
						gsl.#SpireUpstream & {
							#context: {
								globals.globals
								service_name: "edge"
							}

							#subjects: ["robot-shop-web"]
						}

						namespace:       "robot-shop"
						target_listener: "web"
					}
				}
			}
		}
	}
}

exports: "web": web
