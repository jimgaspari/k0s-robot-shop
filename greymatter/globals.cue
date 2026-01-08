package globals

import (
	gsl "greymatter.io/gsl/spec/v1"
)

globals: gsl.#DefaultContext & {
	edge_host: ""
	namespace: "robot-shop"

	mesh: {
		name: string
	}
}
