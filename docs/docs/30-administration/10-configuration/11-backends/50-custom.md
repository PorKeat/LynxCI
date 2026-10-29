# Custom

If none of our backends fit your use case, you can write your own. To do this, implement the interface `“go.lynx-ci.org/lynx-ci/lynx-ci/v3/pipeline/backend/types”.backend` and create a custom agent that uses your backend:

```go
package main

import (
  "github.com/PorKeat/LynxCI/cmd/agent/core"
  backendTypes "github.com/PorKeat/LynxCI/pipeline/backend/types"
)

func main() {
  core.RunAgent([]backendTypes.Backend{
    yourBackend,
  })
}
```
