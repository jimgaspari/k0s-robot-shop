package robot_shop

import (
	gsl "greymatter.io/gsl/spec/v1"
	"robot-shop.module/greymatter:globals"
)

mysql: gsl.#Service & {
	context: mysql.#NewContext & globals

	name:            "mysql"
	display_name:    "Robot Shop Mysql"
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
		"mysql": {
			gsl.#TCPListener
			gsl.#SpireListener & {
				#context: context.SpireContext
				#subjects: ["robot-shop-ratings", "robot-shop-shipping"]
			}

			upstream: {
				gsl.#Upstream

				name: "127.0.0.1:3306"

				instances: [
					{
						host: "127.0.0.1"
						port: 3306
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

exports: "mysql": mysql
