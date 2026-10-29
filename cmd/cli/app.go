// Copyright 2021 Woodpecker Authors
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

package main

import (
	"github.com/urfave/cli/v3"

	"github.com/PorKeat/LynxCI/cli/admin"
	"github.com/PorKeat/LynxCI/cli/common"
	"github.com/PorKeat/LynxCI/cli/context"
	"github.com/PorKeat/LynxCI/cli/exec"
	"github.com/PorKeat/LynxCI/cli/info"
	"github.com/PorKeat/LynxCI/cli/lint"
	"github.com/PorKeat/LynxCI/cli/org"
	"github.com/PorKeat/LynxCI/cli/pipeline"
	"github.com/PorKeat/LynxCI/cli/repo"
	"github.com/PorKeat/LynxCI/cli/setup"
	"github.com/PorKeat/LynxCI/cli/update"
	"github.com/PorKeat/LynxCI/cmd/shared"
	"github.com/PorKeat/LynxCI/version"
)

//go:generate go run docs.go app.go
func newApp() *cli.Command {
	app := &cli.Command{}
	app.Name = "lynx-ci-cli"
	app.Description = "LynxCI command line utility"
	app.Version = version.String()
	app.Usage = "command line utility"
	app.Flags = common.GlobalFlags
	app.Before = common.Before
	app.After = common.After
	app.Suggest = true
	app.EnableShellCompletion = true
	app.ConfigureShellCompletionCommand = func(c *cli.Command) {
		c.Hidden = false
		c.Usage = "generate completion script for the specified shell"
	}
	app.Commands = []*cli.Command{
		admin.Command,
		context.Command,
		{
			Name:   "decode-base64",
			Usage:  "decodes a base64 string",
			Hidden: true, // internal helper for local backend and cmd
			Action: shared.Base64Decoder,
		},
		exec.Command,
		info.Command,
		lint.Command,
		org.Command,
		pipeline.Command,
		repo.Command,
		setup.Command,
		update.Command,
	}

	return app
}
