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

using System.Collections.Generic;
using System.Diagnostics;

using Microsoft.Extensions.Logging;

using Modulus.ChatGPS.Logging;

using OpenTelemetry;
using OpenTelemetry.Logs;

using Xunit;

namespace Modulus.ChatGPS.Tests;

public class LogRecordExtensionProcessorTests
{
    // LogRecord cannot be constructed directly (its constructors are internal in the
    // OpenTelemetry 1.22 package), so these tests drive the processor through a real
    // OpenTelemetry logging pipeline and capture the record's attributes in OnEnd.
    private sealed class CapturingProcessor : LogRecordExtensionProcessor
    {
        public List<KeyValuePair<string, object?>> CapturedAttributes { get; } = new();

        public override void OnEnd(LogRecord logRecord)
        {
            base.OnEnd(logRecord);

            if ( logRecord.Attributes is not null )
            {
                this.CapturedAttributes.AddRange( logRecord.Attributes );
            }
        }
    }

    private sealed class PlainCapturingProcessor : BaseProcessor<LogRecord>
    {
        public List<KeyValuePair<string, object?>> CapturedAttributes { get; } = new();

        public override void OnEnd(LogRecord logRecord)
        {
            if ( logRecord.Attributes is not null )
            {
                this.CapturedAttributes.AddRange( logRecord.Attributes );
            }
        }
    }

    private static List<KeyValuePair<string, object?>> EmitLogAndCapture( bool useExtensionProcessor )
    {
        var extensionProcessor = new CapturingProcessor();

        var plainProcessor = new PlainCapturingProcessor();

        using var loggerFactory = LoggerFactory.Create( loggingBuilder =>
        {
            loggingBuilder.SetMinimumLevel( LogLevel.Trace );

            loggingBuilder.AddOpenTelemetry( options =>
            {
                if ( useExtensionProcessor )
                {
                    options.AddProcessor( extensionProcessor );
                }
                else
                {
                    options.AddProcessor( plainProcessor );
                }
            });
        });

        var logger = loggerFactory.CreateLogger( "Modulus.ChatGPS.Tests" );

        logger.LogInformation( "test log message {Value}", 42 );

        return useExtensionProcessor ? extensionProcessor.CapturedAttributes : plainProcessor.CapturedAttributes;
    }

    [Fact]
    public void OnEndPreservesPipelineAttributes()
    {
        var attributes = EmitLogAndCapture( useExtensionProcessor: true );

        // The logging pipeline itself adds these attributes; the extension processor
        // must preserve rather than replace them.
        Assert.Contains( attributes, attribute =>
            attribute.Key == "Value" && (int?)attribute.Value == 42 );

        Assert.Contains( attributes, attribute =>
            attribute.Key == "{OriginalFormat}" && (string?)attribute.Value == "test log message {Value}" );
    }

    [Fact]
    public void OnEndAddsProcessAndThreadAttributes()
    {
        var attributes = EmitLogAndCapture( useExtensionProcessor: true );

        Assert.Contains( attributes, attribute => attribute.Key == "ProcessId"
            && (int?)attribute.Value == Process.GetCurrentProcess().Id );

        Assert.Contains( attributes, attribute => attribute.Key == "ThreadId" );
    }

    [Fact]
    public void OnEndAddsExactlyTwoAttributes()
    {
        var baselineAttributes = EmitLogAndCapture( useExtensionProcessor: false );

        var extendedAttributes = EmitLogAndCapture( useExtensionProcessor: true );

        // The extension processor adds exactly ProcessId and ThreadId to whatever
        // attributes the pipeline already produced.
        Assert.Equal( baselineAttributes.Count + 2, extendedAttributes.Count );
    }
}