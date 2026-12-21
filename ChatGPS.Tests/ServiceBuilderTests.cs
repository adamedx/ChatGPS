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

using Microsoft.Extensions.Logging.Abstractions;

using Modulus.ChatGPS.Models;

using Xunit;

namespace Modulus.ChatGPS.Tests;

public class ServiceBuilderTests
{
    [Fact]
    public void WithLoggerFactoryCannotBeSpecifiedTwice()
    {
        var builder = ServiceBuilder.CreateBuilder();

        builder.WithLoggerFactory( NullLoggerFactory.Instance );

        Assert.Throws<ArgumentException>( () => builder.WithLoggerFactory( NullLoggerFactory.Instance ) );
    }

    [Fact]
    public void WithOptionsCannotBeSpecifiedTwice()
    {
        var builder = ServiceBuilder.CreateBuilder();

        builder.WithOptions( new AiOptions() );

        Assert.Throws<ArgumentException>( () => builder.WithOptions( new AiOptions() ) );
    }

    [Fact]
    public void BuildThrowsWhenNoOptionsAreSpecified()
    {
        var builder = ServiceBuilder.CreateBuilder();

        Assert.Throws<ArgumentException>( () => builder.Build() );
    }
}