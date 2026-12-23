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
Creates a new reference to a language model hosted either locally or as a remote service. The model can be used to create chat sessions.

.DESCRIPTION
A chat session is a communication channel between the user and an AI language model. The New-ChatModel command defines that latter participant, the language model.

New-ChatModel supports both locally hosted models stored in the local device's file system, as well as cloud-hosted models.

.PARAMETER Name
Optional friendly but unique name for the model. This name will be displayed when using commands to enumerate models that you may want to choose to interact with through a chat session. If the parameter is not specified, the name of the model will be auto-generated.

.PARAMETER Provider
Specifies the language model provider, such as OpenAI, AzureOpenAI, Anthropic, LocalOnnx, etc..

.PARAMETER ModelIdentifier
This parameter may be required for certain providers, particularly for local models.

.PARAMETER ApiEndpoint
For remotely hosted models, the API URI that enables access to the model.

.PARAMETER ApiKey
Some remotely hosted models that require authentication may support a symmetric key that can be specified through this parameter. On the Windows platform, this parameter must be specified as an encrypted value of the symmetric key. To obtain an encrypted value, use the Get-ChatEncryptedUnicodeKeyCredential command. On non-Windows systems or if the PlainTextApiKey option is specified, the parameter is specified via plaintext rather than as a securestring. To avoid the value of the plaintext key being present in command history, use a command to read it from a secure location such as an Azure KeyVault or a local file with sufficient security measures in place, assign the value of the key to a PowerShell variable, and then use that variable to specify the value of the ApiKey parameter.

.PARAMETER ReadApiKey
Specify the ReadApiKey parameter to supply secure, interactive input for the API key instead of supplying it via the ApiKey or PlainTextApiKey parameters.

.PARAMETER PlainTextApiKey
Specify this if the ApiKey parameter being specified uses plaintext. This parameter should only be used for troubleshooting such as confirming that the actual value of the API key is correct before using encryption.

.PARAMETER NoAuthentication
Specifies that this model does not require authentication, e.g. no OAuth or API key is required, the API can be accessed anonymously. This is useful when accessing a locally hosted model over http protocol for instance.

.PARAMETER TenantId
For use with remote models that use Entra ID authentication, optionally specify the Entra ID tenant identifier (GUID) to sign into when not using API key access. This is useful when multiple accounts are signed in on the device through Login-AzAccount, az login, or other mechanisms to ensure that the correct account is used to access the model.

.PARAMETER LocalModelPath
For local models such as those supported by the LocalOnnx provider this is the path to the local model in the executing device's file system.

.PARAMETER LocalModelProvider
Optionally Specifies arbitrary provider-specific configuration options for a local model, where provider in this case refers to the locally used inferencing mechanism such as CPU-based inferencing (typically the default) or GPU-based inferencing through DirectML or CUDA. If you're using Onnx libraries for example you can use DirectML by specifying "dml" for this parameter, or use CUDA by specifying "cuda".Other values may be available depending on the particular model and the version of the local inferencing libraries used by ChatGPS and generally installed transparently by Install-ChatAddOn. These providers may need additional configuration, which can be specified through the additional LocalModelProviderOptions parameter. Note that because these providers are specific to a version of the inferencing library, ChatGPS is not able to validate the values you specify, they are simply passed through to the inferencing library; consult the library's documentation (e.g. .NET Onnx library for instance) to idetify valid provider values that will work with your chosen model. Note that this value is optional -- a safe default likely to work on your system will be used when this is not specified, so specify this only when you need to get features or performance not available by default (e.g. GPU acceleration to greatly speed up inferencing).

.PARAMETER LocalModelProviderOptions
Specifies a hash table of key-value pairs for configuration values specific to the provider specified by the LocalModelProvider. These options are specific to the library used for inferencing for the given provider, so consult documentation if needed for more information.

.PARAMETER NoValidate
By default, some parameters given to the model, such as a local file system path, are validated by the command and it will fail if the validation conditions (e.g. existence of a file for the model at the specified local file system path) are not satisfied. Specify this value to skip the validation; this is useful when defining models that may not currently be accessible but will be at some later time.

.PARAMETER NoSave
By default, all models created by the New-ChatModel command are saved in a list of models that can be viewed by the Get-ChatModel command and removed by the Remove-ChatModel commands. Specify the NoSave parameter so that New-ChatModel does not add the model created by this invocation to the model list. This is useful for testing or other scenarios in which the model usage is considered "temporary" or "disposable."

.OUTPUTS
Returns an object representing the newly created model.

.EXAMPLE

.LINK
Remove-ChatModel
Get-ChatModel
Connect-ChatSession
#>
function New-ChatModel {
    [cmdletbinding(positionalbinding=$false)]
    [OutputType('ModelDeployment')]
    param(
        [string] $Name,

        [validateset('Anthropic', 'AzureOpenAI', 'Google', 'LocalOnnx', 'Ollama', 'OpenAI')]
        [string] $Provider,

        [parameter(parametersetname='localmodel', mandatory=$true)]
        [parameter(parametersetname='remoteaiservice')]
        [string] $ModelIdentifier,

        [parameter(parametersetname='remoteaiservice')]
        [Uri] $ApiEndpoint,

        [parameter(parametersetname='remoteaiservice')]
        [string] $ApiKey = $null,

        [parameter(parametersetname='remoteaiservice')]
        [switch] $ReadApiKey,

        [parameter(parametersetname='remoteaiservice')]
        [switch] $PlainTextApiKey,

        [switch] $NoAuthentication,

        [parameter(parametersetname='remoteaiservice')]
        [string] $TenantId,

        [parameter(parametersetname='localmodel', mandatory=$true)]
        [string] $LocalModelPath,

        [parameter(parametersetname='localmodel')]
        [string] $LocalModelProvider,

        [parameter(parametersetname='localmodel')]
        [Hashtable] $LocalModelProviderOptions,

        [switch] $NoValidate
    )


    $userInputKey = if ( $ReadApiKey.IsPresent ) {
        if ( ! $ApiKey -and ! $PlainTextApiKey.IsPresent ) {
            Get-ChatEncryptedUnicodeKeyCredential
        } else {
            throw [ArgumentException]::new("The ApiKey parameter may not be specified when the ReadApiKey parameter is also present -- specify only one of these parameters")
        }
    }

    if ( $ApiKey ) {
        if ( $PlainTextApiKey.IsPresent ) {
            write-warning "An API key was specified and the PlainTextApiKey parameter was specified. To ensure the key does not leak, use a variable if possible to specify its value to the command rather than directly specifying the value to the command."
        } elseif ( $TenantId -or  $LocalModelPath ) {
            throw [ArgumentException]::new("The TenantId parameter is not valid when API key authentication is used or when accessing a local model")
        }
    } elseif ( $PlainTextApiKey.IsPresent ) {
        throw [ArgumentException]::new("The PlainText ApiKey parameter may only be specified when the ApiKey parameter is also specified.")
    }

    # Somehow a null ApiKey gets set to '' which causes issues, force it to $null via !!
    $targetApiKey = $userInputKey ? $userInputKey : ( !! $ApiKey ? $ApiKey : $null )

    $options = [Modulus.ChatGPS.Models.AiOptions]::new()

    $options.ApiEndpoint = $ApiEndpoint
    $options.ModelIdentifier = $ModelIdentifier
    $options.ServiceIdentifier = $null
    $options.ApiKey = $targetApiKey
    $options.TokenLimit = $null
    $options.LocalModelPath = $LocalModelPath
    $options.LocalModelProvider = $LocalModelProvider
    if ( $LocalModelProviderOptions ) {

        if ( ! $LocalModelProvider ) {
            throw [ArgumentException]::new("The LocaModelProviderOptions parameter may not be specified when the LocalModelProvider parameter is unspecified.")
        }

        $options.LocalModelProviderOptions = [System.Collections.Generic.Dictionary[string,string]]::new()
        foreach ( $entry in $LocalModelProviderOptions.GetEnumerator() ) {
            $options.LocalModelProviderOptions[[string] $entry.Key] = [string] $entry.Value
        }
    }

    $options.TenantId = $TenantId
    $options.PlainTextApiKey = $PlainTextApiKey.IsPresent
    $options.NoAuthentication = $NoAuthentication.IsPresent

    $isLocal = !  ( ! $options.LocalModelPath )

    if ( $Provider ) {
        $options.Provider = ( [Modulus.ChatGPS.Models.ModelProvider] $Provider ).ToString()
    } else {
        if ( ! $isLocal ) {
            $options.Provider = if ( $options.ApiEndpoint ) {
                'AzureOpenAI'
            } else {
                'OpenAI'
            }
        } else {
            $options.Provider = 'LocalOnnx'
        }
    }

    if ( $isLocal ) {
        if ( ! $NoValidate.IsPresent -and ! ( test-path $options.LocalModelPath ) ) {
            throw [System.IO.FileNotFoundException]::new(
                "The path $($options.LocalModelPath) specified for a local model could not be found. " +
                "Specify a valid model path in the local file system and retry the operation.")
        }
    }

    $targetName = if ( $Name ) {
        $Name
    } else {
        if ( GetModelDeployment $ModelIdentifier) {
            "$($ModelIdentifier)-$((new-guid).Guid)"
        } else {
            $ModelIdentifier
        }
    }

    $newModel = NewModelDeployment $targetName $options

    AddModelDeployment $newModel

    $newModel
}
