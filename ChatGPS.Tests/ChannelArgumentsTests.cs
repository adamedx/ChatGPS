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

using Modulus.ChatGPS.Proxy;

using Xunit;

namespace Modulus.ChatGPS.Tests;

internal class TestChannel : Channel
{
    internal TestChannel( string proxyHostPath, int idleTimeoutMs, string? logFilePath, string? logLevel ) :
        base( proxyHostPath, idleTimeoutMs, logFilePath, logLevel )
    {
    }

    public string RenderArguments()
    {
        return base.GetCommandArguments();
    }
}

public class ChannelArgumentsTests
{
    [Fact]
    public void WithoutLoggingArgumentsOnlyTimeoutIsSpecified()
    {
        var channel = new TestChannel( "proxy.exe", 60000, null, null );

        Assert.Equal( "--timeout 60000", channel.RenderArguments() );
    }

    [Fact]
    public void LogLevelIsIncludedWhenSpecified()
    {
        var channel = new TestChannel( "proxy.exe", 60000, null, "Debug" );

        Assert.Contains( "--debuglevel Debug", channel.RenderArguments() );
    }

    [Fact]
    public void LogFilePathIsIncludedWhenSpecified()
    {
        var channel = new TestChannel( "proxy.exe", 60000, @"C:\logs\ChatGPSProxy.log", null );

        Assert.Contains( "--logfile", channel.RenderArguments() );
        Assert.Contains( @"C:\logs\ChatGPSProxy.log", channel.RenderArguments() );
    }

    [Fact]
    public void LogFilePathWithSpacesIsQuoted()
    {
        var channel = new TestChannel( "proxy.exe", 60000, @"C:\log dir\ChatGPSProxy.log", null );

        Assert.Contains( @"--logfile ""C:\log dir\ChatGPSProxy.log""", channel.RenderArguments() );
    }
}