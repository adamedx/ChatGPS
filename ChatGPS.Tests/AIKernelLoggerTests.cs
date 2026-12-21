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

using System.Reflection;

using Microsoft.Extensions.AI;

using Microsoft.Extensions.Logging.Abstractions;

using Modulus.ChatGPS.Services;

using Xunit;

namespace Modulus.ChatGPS.Tests;

internal sealed class StubChatClient : Microsoft.Extensions.AI.IChatClient
{
    public Task<Microsoft.Extensions.AI.ChatResponse> GetResponseAsync(
        IEnumerable<Microsoft.Extensions.AI.ChatMessage> messages,
        Microsoft.Extensions.AI.ChatOptions? options = null,
        CancellationToken cancellationToken = default )
    {
        throw new NotImplementedException();
    }

    public IAsyncEnumerable<Microsoft.Extensions.AI.ChatResponseUpdate> GetStreamingResponseAsync(
        IEnumerable<Microsoft.Extensions.AI.ChatMessage> messages,
        Microsoft.Extensions.AI.ChatOptions? options = null,
        CancellationToken cancellationToken = default )
    {
        throw new NotImplementedException();
    }

    public object? GetService( Type serviceType, object? state = null )
    {
        return null;
    }

    public void Dispose()
    {
    }
}

public class AIKernelLoggerTests
{
    private static object? GetChatClient( AIKernel kernel )
    {
        return typeof( AIKernel ).GetField( "chatClient", BindingFlags.NonPublic | BindingFlags.Instance )?.GetValue( kernel );
    }

    private static bool GetHasLogger( AIKernel kernel )
    {
        var value = typeof( AIKernel ).GetField( "hasLogger", BindingFlags.NonPublic | BindingFlags.Instance )?.GetValue( kernel );

        return value is bool boolValue && boolValue;
    }

    [Fact]
    public void AddLoggerWithNullFactoryDoesNotWrapClient()
    {
        var stubClient = new StubChatClient();

        var kernel = new AIKernel( stubClient );

        kernel.AddLogger( null );

        Assert.Same( stubClient, GetChatClient( kernel ) );
        Assert.False( GetHasLogger( kernel ) );
    }

    [Fact]
    public void AddLoggerWithFactoryWrapsClientExactlyOnce()
    {
        var stubClient = new StubChatClient();

        var kernel = new AIKernel( stubClient );

        kernel.AddLogger( NullLoggerFactory.Instance );

        Assert.NotSame( stubClient, GetChatClient( kernel ) );
        Assert.True( GetHasLogger( kernel ) );

        var wrappedClient = GetChatClient( kernel );

        kernel.AddLogger( NullLoggerFactory.Instance );

        Assert.Same( wrappedClient, GetChatClient( kernel ) );
    }
}