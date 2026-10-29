# lynx-ci-go

```Go
import (
  "github.com/PorKeat/LynxCI/lynx-ci-go/lynx-ci"
  "golang.org/x/oauth2"
)

const (
  token = "dummyToken"
  host  = "http://lynx-ci.company.tld"
)

func main() {
  // create an http client with oauth authentication.
  config := new(oauth2.Config)
  authenticator := config.Client(
    oauth2.NoContext,
    &oauth2.Token{
      AccessToken: token,
    },
  )

  // create the lynx-ci client with authenticator
  client := lynx-ci.NewClient(host, authenticator)

  // gets the current user
  user, err := client.Self()
  fmt.Println(user, err)

  // gets the named repository information
  repo, err := client.RepoLookup("PorKeat/LynxCI")
  fmt.Println(repo, err)
}
```
