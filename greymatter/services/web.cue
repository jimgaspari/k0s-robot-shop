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
				"/": {
					prefix_rewrite: "/"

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

		"user": {
			gsl.#AutoEgressListener

			custom_headers: [
				{
					key:   "x-forwarded-proto"
					value: "https"
				},
			]

			domains: [
				"user:8080",
			]

			routes: {
				"/": {
					prefix_rewrite: "/"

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

		"cart": {
			gsl.#AutoEgressListener

			custom_headers: [
				{
					key:   "x-forwarded-proto"
					value: "https"
				},
			]

			domains: [
				"cart:8080",
			]

			routes: {
				"/": {
					prefix_rewrite: "/"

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
			}
		}

		"ratings": {
			gsl.#AutoEgressListener

			custom_headers: [
				{
					key:   "x-forwarded-proto"
					value: "https"
				},
			]

			domains: [
				"ratings:80",
			]

			routes: {
				"/": {
					prefix_rewrite: "/"

					upstreams: {
						"ratings": {
							gsl.#Upstream
							gsl.#SpireUpstream & {
								#context: context.SpireContext
								#subjects: ["robot-shop-ratings"]
							}

							namespace:       "robot-shop"
							target_listener: "ratings"
						}
					}
				}
			}
		}

		"payment": {
			gsl.#AutoEgressListener

			custom_headers: [
				{
					key:   "x-forwarded-proto"
					value: "https"
				},
			]

			domains: [
				"payment:8080",
			]

			routes: {
				"/": {
					prefix_rewrite: "/"

					upstreams: {
						"payment": {
							gsl.#Upstream
							gsl.#SpireUpstream & {
								#context: context.SpireContext
								#subjects: ["robot-shop-payment"]
							}

							namespace:       "robot-shop"
							target_listener: "payment"
						}
					}
				}
			}
		}

		"shipping": {
			gsl.#AutoEgressListener

			custom_headers: [
				{
					key:   "x-forwarded-proto"
					value: "https"
				},
			]

			domains: [
				"shipping:8080",
			]

			routes: {
				"/": {
					prefix_rewrite: "/"

					upstreams: {
						"shipping": {
							gsl.#Upstream
							gsl.#SpireUpstream & {
								#context: context.SpireContext
								#subjects: ["robot-shop-shipping"]
							}

							namespace:       "robot-shop"
							target_listener: "shipping"
						}
					}
				}
			}
		}
	}
}

exports: "web": web
