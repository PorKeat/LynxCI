// Copyright 2022 Woodpecker Authors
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

package config_test

import (
	"fmt"
	"path/filepath"
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/mock"
	"github.com/stretchr/testify/require"

	"github.com/PorKeat/LynxCI/server/forge/mocks"
	forge_types "github.com/PorKeat/LynxCI/server/forge/types"
	"github.com/PorKeat/LynxCI/server/model"
	"github.com/PorKeat/LynxCI/server/services/config"
	"github.com/PorKeat/LynxCI/shared/constant"
)

func TestFetch(t *testing.T) {
	t.Parallel()

	type file struct {
		name string
		data []byte
	}

	dummyData := []byte("TEST")

	testTable := []struct {
		name              string
		repoConfig        string
		files             []file
		expectedFileNames []string
		wantErr           bool
	}{
		{
			name:       "Default config - .lynx-ci/",
			repoConfig: "",
			files: []file{{
				name: ".lynx-ci/text.txt",
				data: dummyData,
			}, {
				name: ".lynx-ci/release.yml",
				data: dummyData,
			}, {
				name: ".lynx-ci/image.png",
				data: dummyData,
			}},
			expectedFileNames: []string{
				".lynx-ci/release.yml",
			},
			wantErr: false,
		},
		{
			name:       "Default config with .yaml - .lynx-ci/",
			repoConfig: "",
			files: []file{{
				name: ".lynx-ci/text.txt",
				data: dummyData,
			}, {
				name: ".lynx-ci/release.yaml",
				data: dummyData,
			}, {
				name: ".lynx-ci/image.png",
				data: dummyData,
			}},
			expectedFileNames: []string{
				".lynx-ci/release.yaml",
			},
			wantErr: false,
		},
		{
			name:       "Default config with .yaml, .yml mix - .lynx-ci/",
			repoConfig: "",
			files: []file{{
				name: ".lynx-ci/text.txt",
				data: dummyData,
			}, {
				name: ".lynx-ci/release.yaml",
				data: dummyData,
			}, {
				name: ".lynx-ci/other.yml",
				data: dummyData,
			}, {
				name: ".lynx-ci/image.png",
				data: dummyData,
			}},
			expectedFileNames: []string{
				".lynx-ci/release.yaml",
				".lynx-ci/other.yml",
			},
			wantErr: false,
		},
		{
			name:       "Default config check .lynx-ci.yaml before .lynx-ci.yml",
			repoConfig: "",
			files: []file{{
				name: ".lynx-ci.yaml",
				data: dummyData,
			}, {
				name: ".lynx-ci.yml",
				data: dummyData,
			}},
			expectedFileNames: []string{
				".lynx-ci.yaml",
			},
			wantErr: false,
		},
		{
			name:       "Override via API with custom config",
			repoConfig: "",
			files: []file{{
				name: ".lynx-ci.yml",
				data: dummyData,
			}},
			expectedFileNames: []string{
				".lynx-ci.yml",
			},
			wantErr: false,
		},
		{
			name:       "Use old config on 204 response",
			repoConfig: "",
			files: []file{{
				name: ".lynx-ci.yaml",
				data: dummyData,
			}},
			expectedFileNames: []string{
				".lynx-ci.yaml",
			},
			wantErr: false,
		},
		{
			name:              "Default config - Empty repo",
			repoConfig:        "",
			files:             []file{},
			expectedFileNames: []string{},
			wantErr:           true,
		},
		{
			name:       "Default config - Additional sub-folders",
			repoConfig: "",
			files: []file{{
				name: ".lynx-ci/test.yml",
				data: dummyData,
			}, {
				name: ".lynx-ci/sub-folder/config.yml",
				data: dummyData,
			}},
			expectedFileNames: []string{
				".lynx-ci/test.yml",
			},
			wantErr: false,
		},
		{
			name:       "Default config - Additional none .yml files",
			repoConfig: "",
			files: []file{{
				name: ".lynx-ci/notes.txt",
				data: dummyData,
			}, {
				name: ".lynx-ci/image.png",
				data: dummyData,
			}, {
				name: ".lynx-ci/test.yml",
				data: dummyData,
			}},
			expectedFileNames: []string{
				".lynx-ci/test.yml",
			},
			wantErr: false,
		},
		{
			name:       "Default config - Empty Folder",
			repoConfig: " ",
			files: []file{{
				name: ".lynx-ci/.keep",
				data: dummyData,
			}, {
				name: ".lynx-ci.yml",
				data: nil,
			}, {
				name: ".lynx-ci.yaml",
				data: dummyData,
			}},
			expectedFileNames: []string{
				".lynx-ci.yaml",
			},
			wantErr: false,
		},
		{
			name:       "Special config - folder (ignoring default files)",
			repoConfig: ".my-ci-folder/",
			files: []file{{
				name: ".lynx-ci/test.yml",
				data: dummyData,
			}, {
				name: ".lynx-ci.yml",
				data: dummyData,
			}, {
				name: ".lynx-ci.yaml",
				data: dummyData,
			}, {
				name: ".my-ci-folder/test.yml",
				data: dummyData,
			}},
			expectedFileNames: []string{
				".my-ci-folder/test.yml",
			},
			wantErr: false,
		},
		{
			name:       "Special config - folder",
			repoConfig: ".my-ci-folder/",
			files: []file{{
				name: ".my-ci-folder/test.yml",
				data: dummyData,
			}},
			expectedFileNames: []string{
				".my-ci-folder/test.yml",
			},
			wantErr: false,
		},
		{
			name:       "Special config - subfolder",
			repoConfig: ".my-ci-folder/my-config/",
			files: []file{{
				name: ".my-ci-folder/my-config/test.yml",
				data: dummyData,
			}},
			expectedFileNames: []string{
				".my-ci-folder/my-config/test.yml",
			},
			wantErr: false,
		},
		{
			name:       "Special config - file",
			repoConfig: ".config.yml",
			files: []file{{
				name: ".config.yml",
				data: dummyData,
			}},
			expectedFileNames: []string{
				".config.yml",
			},
			wantErr: false,
		},
		{
			name:       "Special config - file inside subfolder",
			repoConfig: ".my-ci-folder/sub-folder/config.yml",
			files: []file{{
				name: ".my-ci-folder/sub-folder/config.yml",
				data: dummyData,
			}},
			expectedFileNames: []string{
				".my-ci-folder/sub-folder/config.yml",
			},
			wantErr: false,
		},
		{
			name:              "Special config - empty repo",
			repoConfig:        ".config.yml",
			files:             []file{},
			expectedFileNames: []string{},
			wantErr:           true,
		},
	}

	for _, tt := range testTable {
		t.Run(tt.name, func(t *testing.T) {
			repo := &model.Repo{Owner: "laszlocph", Name: "multipipeline", Config: tt.repoConfig}

			f := new(mocks.MockForge)
			dirs := make(map[string][]*forge_types.FileMeta)
			for _, file := range tt.files {
				f.On("File", mock.Anything, mock.Anything, mock.Anything, mock.Anything, file.name).Once().Return(file.data, nil)
				path := filepath.Dir(file.name)
				if path != "." {
					dirs[path] = append(dirs[path], &forge_types.FileMeta{
						Name: file.name,
						Data: file.data,
					})
				}
			}

			for path, files := range dirs {
				f.On("Dir", mock.Anything, mock.Anything, mock.Anything, mock.Anything, path).Once().Return(files, nil)
			}

			// if the previous mocks do not match return not found errors
			f.On("File", mock.Anything, mock.Anything, mock.Anything, mock.Anything, mock.Anything).Return(nil, fmt.Errorf("file not found"))
			f.On("Dir", mock.Anything, mock.Anything, mock.Anything, mock.Anything, mock.Anything).Return(nil, fmt.Errorf("directory not found"))

			configFetcher := config.NewForge(
				time.Second*3,
				3,
				constant.DefaultConfigOrder,
				[]string{".yaml", ".yml"},
			)
			files, err := configFetcher.Fetch(
				t.Context(),
				f,
				&model.User{AccessToken: "xxx"},
				repo,
				&model.Pipeline{Commit: "89ab7b2d6bfb347144ac7c557e638ab402848fee"},
				nil,
				false,
			)
			if tt.wantErr {
				require.Error(t, err, "expected an error")
			} else {
				require.NoError(t, err, "error fetching config")
			}

			matchingFiles := make([]string, len(files))
			for i := range files {
				matchingFiles[i] = files[i].Name
			}
			assert.ElementsMatch(t, tt.expectedFileNames, matchingFiles, "expected some other pipeline files")
		})
	}
}
