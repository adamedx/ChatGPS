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
using OpenTelemetry;
using OpenTelemetry.Logs;

namespace Modulus.ChatGPS.Logging;

public class LogRecordExtensionProcessor : BaseProcessor<LogRecord>
{
    public override void OnEnd(LogRecord logRecord)
    {
        base.OnEnd(logRecord);

        var managedThreadId = System.Threading.Thread.CurrentThread.ManagedThreadId;
        var processId = System.Diagnostics.Process.GetCurrentProcess().Id;

        // Preserve any attributes already set by the logging pipeline rather than
        // replacing them, so information like the original log level is not discarded.
        var attributes = new List<KeyValuePair<string, object?>>();

        if ( logRecord.Attributes is not null )
        {
            attributes.AddRange( logRecord.Attributes );
        }

        attributes.Add(new KeyValuePair<string, object?>("ProcessId", processId));
        attributes.Add(new KeyValuePair<string, object?>("ThreadId", managedThreadId));

        logRecord.Attributes = attributes;
    }
}
