package robot_shop

import (
	gsl "greymatter.io/gsl/spec/v1"
	"robot-shop.module/greymatter:globals"
)

redis: gsl.#Service & {
	context: redis.#NewContext & globals

	name:            "redis"
	display_name:    "Robot Shop Redis"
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
		"redis": {
			gsl.#TCPListener
			gsl.#SpireListener & {
				#context: context.SpireContext
				#subjects: ["robot-shop-cart", "robot-shop-user"]
			}

			upstream: {
				gsl.#Upstream

				name: "127.0.0.1:6379"

				instances: [
					{
						host: "127.0.0.1"
						port: 6379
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

exports: "redis": redis
