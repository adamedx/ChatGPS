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
Removes a model from the list of defined chat models maintained by commands like Get-ChatModel.

.DESCRIPTION

.PARAMETER Name
The name of the model to be removed.

.OUTPUTS
None.

.EXAMPLE

.LINK
New-ChatModel
Get-ChatModel
#>
function Remove-ChatModel {
    [cmdletbinding(positionalbinding=$false)]
    param(
        [parameter(mandatory=$true, parametersetname='bymodelname', position=0)]
        $Name,

        [parameter(parametersetname='bymodel', mandatory=$true, valuefrompipeline=$true)]
        [PSTypeName('ModelDeployment')] $Model,

        [switch] $Force
    )

    begin {
    }

    process {
        $currentModel = Get-ChatModel -Current -ErrorAction Ignore

        $targetName = if ( $Model ) {
            $Model.Name
        } else {
            $Name
        }

        if ( $currentModel -and $currentModel.Name -eq $targetName ) {
            if ( $Force.IsPresent ) {
                write-warning "Removing model '$targetName' being used for current session due to Force parameter."
            } else {
                write-error "Specified model '$targetName' is in use by the current session and may not be removed without specifying the Force parameter."
            }
        }

        RemoveModelDeployment $targetName
    }

    end {
    }
}

RegisterModelCompleter Remove-ChatModel Name
