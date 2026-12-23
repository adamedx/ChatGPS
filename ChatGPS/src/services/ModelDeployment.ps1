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

function NewModelDeploymentFromParameters {
    param (
        [string] $name,
        [Modulus.ChatGPS.Models.ModelProvider] $provider,
        [string] $modelIdentifier,
        [Uri] $apiEndpoint,
        [string] $localModelPath,
        [string] $localModelProvider,
        [System.Collections.Generic.Dictionary[string, string]] $localModelProviderOptions,
        [bool] $noAuthentication,
        [string] $apiKey,
        [bool] $plainTextApiKey,
        [string] $defaultTenantId
    )

    $model = NewModelDeployment $name

    $model.options = [Modulus.ChatGPS.Models.AiOptions]::new()

    $model.options.Provider = $provider.ToString()
    $model.options.ModelIdentifier = $modelIdentifier
    $model.options.apiEndpoint = $apiEndpoint
    $model.options.LocalModelProviderOptions = $localModelProviderOptions
    $model.options.LocalModelProvider = $localModelProvider
    $model.options.noAuthentication = $noAuthentication
    $model.options.apiKey = $apiKey
    $model.options.plainTextApiKey = $plainTextApiKey
    $model.options.TenantId = $defaultTenantId

    $model
}

function NewModelDeployment([string] $name, [Modulus.ChatGPS.Models.AiOptions] $options) {

    if ( ! $name ) {
        throw "A name must be specified to create a model, but an empty name was given."
    }

    $targetOptions = if ( $options ) {
        $options
    } else {
        ([Modulus.ChatGPS.Models.AiOptions]::new())
    }

    [PSCustomObject] @{
        Name = $name
        Options = $targetOptions
        PSTypeName = 'ModelDeployment'
    }
}

class ModelDeployment {
    ModelDeployment(
        [string] $name,
        [Modulus.ChatGPS.Models.ModelProvider] $provider,
        [string] $modelIdentifier,
        [Uri] $apiEndpoint,
        [string] $localModelPath,
        [string] $localModelProvider,
        [System.Collections.Generic.Dictionary[string, string]] $localModelProviderOptions,
        [bool] $noAuthentication,
        [string] $apiKey,
        [bool] $plainTextApiKey,
        [string] $defaultTenantId) {
            $this.name = $name
            $this.options = [Modulus.ChatGPS.Models.AiOptions]::new()
            $this.options.Provider = $provider.ToString()
            $this.options.ModelIdentifier = $modelIdentifier
            $this.options.apiEndpoint = $apiEndpoint
            $this.options.LocalModelProviderOptions = $localModelProviderOptions
            $this.options.LocalModelProvider = $localModelProvider
            $this.options.TenantId = $defaultTenantId
        }

    ModelDeployment(
        [string] $name,
        [Modulus.ChatGPS.Models.AiOptions] $options
    ) {
        $this.name = $name
        $this.options = $options
    }

    [string] $name
    [Modulus.ChatGPS.Models.AiOptions] $options
}
