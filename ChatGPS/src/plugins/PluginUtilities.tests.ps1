#
# Copyright (c), Adam Edwards
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

InModuleScope ChatGPS {
    Describe 'The parameter serialization of the ChatGPS internal function Invoke-PowerShellScript used to implement ChatGPS PowerShell plugins' {
        Context 'When parameters are plain .NET values' {
            It 'Should pass a string parameter through to the invoked script' {
                $parameters = [System.Collections.Generic.Dictionary[string,object]]::new()
                $parameters.Add('value', 'hello')

                $result = Invoke-PowerShellScript 'param($value) $value' $parameters

                $result.Trim() | Should -Be 'hello'
            }
        }

        Context 'When a parameter is a System.Text.Json.JsonElement, as produced by function-calling frameworks for object-typed parameters' {
            It 'Should unwrap a JsonElement string to its underlying value' {
                $document = [System.Text.Json.JsonDocument]::Parse('"hostname"')
                $parameters = [System.Collections.Generic.Dictionary[string,object]]::new()
                $parameters.Add('value', $document.RootElement)

                $result = Invoke-PowerShellScript 'param($value) $value' $parameters

                # Regression test: before JsonElement unwrapping was added, ConvertTo-Json
                # serialized the element's CLR properties, so the invoked script received
                # an object whose formatted output contained the ValueKind property name.
                $result.Trim() | Should -Be 'hostname'
                $result | Should -Not -BeLike '*ValueKind*'
            }

            It 'Should unwrap a JsonElement number to its underlying value' {
                $document = [System.Text.Json.JsonDocument]::Parse('42')
                $parameters = [System.Collections.Generic.Dictionary[string,object]]::new()
                $parameters.Add('value', $document.RootElement)

                $result = Invoke-PowerShellScript 'param($value) $value' $parameters

                $result.Trim() | Should -Be '42'
            }

            It 'Should unwrap a JsonElement object so its properties are accessible' {
                $document = [System.Text.Json.JsonDocument]::Parse('{"a":"beta"}')
                $parameters = [System.Collections.Generic.Dictionary[string,object]]::new()
                $parameters.Add('value', $document.RootElement)

                $result = Invoke-PowerShellScript 'param($value) $value.a' $parameters

                $result.Trim() | Should -Be 'beta'
            }

            It 'Should unwrap a JsonElement null to a null parameter' {
                $document = [System.Text.Json.JsonDocument]::Parse('null')
                $parameters = [System.Collections.Generic.Dictionary[string,object]]::new()
                $parameters.Add('value', $document.RootElement)

                $result = Invoke-PowerShellScript 'param($value) if ($null -eq $value) { ''was-null'' } else { ''not-null'' }' $parameters

                $result.Trim() | Should -Be 'was-null'
            }
        }
    }
}
