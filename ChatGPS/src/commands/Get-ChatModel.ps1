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


<#
.SYNOPSIS
Gets information about currently defined chat models created by New-ChatModel or ChatGPS settings configuration.

.DESCRIPTION

.PARAMETER Name
The optional name property of an existing model for which information should be returned. If not specified, all known models will be returned.

.PARAMETER Current
Specify current in order to obtain the model used by the current chat session.

.OUTPUTS
An object that contains information about the specified model(s).

.EXAMPLE
.LINK
New-ChatModel
Get-ChatModel
Connect-ChatSession
#>
function Get-ChatModel {
    [cmdletbinding(positionalbinding=$false)]
    [OutputType('ModelDeployment')]
    param(
        [parameter(parametersetname='byname', position=0)]
        $Name,

        [parameter(parametersetname='current', mandatory=$true)]
        [switch] $Current
    )

    $targetName = if ( $Current.IsPresent ) {
        $currentSession = GetCurrentSession $true

        $sessionInfo = GetSessionSettingsInfo $currentSession

        $modelName = $sessionInfo.SourceSettings.ModelSettings.Name

        if ( ! $modelName ) {
            write-error "No model found for the current session."
        }

        $modelName
    } else {
        $Name
    }

    $model = GetModelDeployment $targetName

    if ( ! $model -and ( $null -ne $Name ) ) {
        write-error "No model with the specified name '$Name' could be found."
    }

    $model
}

RegisterModelCompleter Get-ChatModel Name
