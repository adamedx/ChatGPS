//
// Copyright (c), Adam Edwards
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//

using Modulus.ChatGPS.Models;

using Xunit;

namespace Modulus.ChatGPS.Tests;

public class ChatGPSSessionLogDirectoryTests
{
    [Fact]
    public void CreateSessionSucceedsWhenLogDirectoryDoesNotExist()
    {
        // Sessions are often created well before they are used or purely for
        // configuration, so a non-existent log directory must not fail the connection.
        var missingPath = Path.Combine( Path.GetTempPath(), Guid.NewGuid().ToString() );

        var options = new AiOptions
        {
            ModelIdentifier = "test-model"
        };

        var session = ChatGPS.CreateSession( options, "proxy.exe", "prompt", logDirectoryPath : missingPath );

        Assert.NotNull( session );
    }

    [Fact]
    public void CreateSessionSucceedsWithExistingLogDirectory()
    {
        var existingPath = Path.Combine( Path.GetTempPath(), Guid.NewGuid().ToString() );

        Directory.CreateDirectory( existingPath );

        try
        {
            var options = new AiOptions
            {
                ModelIdentifier = "test-model"
            };

            var session = ChatGPS.CreateSession( options, "proxy.exe", "prompt", logDirectoryPath : existingPath );

            Assert.NotNull( session );
        }
        finally
        {
            Directory.Delete( existingPath );
        }
    }
}