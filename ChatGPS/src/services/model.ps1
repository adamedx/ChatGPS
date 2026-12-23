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

$Models = [ordered] @{}

function CreateModelDeployment {
    param(
        [parameter(mandatory=$true)]
        $name,

        [parameter(mandatory=$true)]
        [Modulus.ChatGPS.Models.AiOptions] $options
    )

    NewModelDeployment $name $options
}

function GetModelDeployment([string] $name) {
    if ( $Name ) {
        $script:Models[$name]
    } else {
        $script:Models.Values
    }
}


function AddModelDeployment([PSTypeName('ModelDeployment')] $model) {
    if ( ! $model.Name -or $model.Name.Length -lt 1 ) {
        throw "The model does not have the required name field"
    }

    $script:Models.Add($model.Name, $model)
}

function RemoveModelDeployment([string] $modelName) {
    $script:Models.Remove($modelName)
}

function RegisterModelCompleter([string] $command, [string] $commandParameterName) {
    $modelCompleter = {
        param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)
        $models = GetModelDeployment | where Name -ne $null | sort-object $parameterName
        $models.Name | where { $_.ToString().StartsWith($wordToComplete, [System.StringComparison]::InvariantCultureIgnoreCase) }
    }

    Register-ArgumentCompleter -commandname $command -ParameterName $commandParameterName -ScriptBlock $modelCompleter
}

