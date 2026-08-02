$ErrorActionPreference = 'Stop'
$assemblyName = [Reflection.AssemblyName]::new('Wifi5GSafeNativeQA_' + [guid]::NewGuid().ToString('N'))
$assembly = [AppDomain]::CurrentDomain.DefineDynamicAssembly($assemblyName, [Reflection.Emit.AssemblyBuilderAccess]::Run)
$module = $assembly.DefineDynamicModule($assemblyName.Name)
$typeBuilder = $module.DefineType('Wifi5GSafe.PowerNativeQA', [Reflection.TypeAttributes]::Public -bor [Reflection.TypeAttributes]::Sealed -bor [Reflection.TypeAttributes]::Abstract)
$attributes = [Reflection.MethodAttributes]::Public -bor [Reflection.MethodAttributes]::Static -bor [Reflection.MethodAttributes]::PinvokeImpl
$method = $typeBuilder.DefinePInvokeMethod('GetPwrCapabilities', 'powrprof.dll', $attributes, [Reflection.CallingConventions]::Standard, [byte], [Type[]]@([IntPtr]), [Runtime.InteropServices.CallingConvention]::Winapi, [Runtime.InteropServices.CharSet]::Auto)
$method.SetImplementationFlags($method.GetMethodImplementationFlags() -bor [Reflection.MethodImplAttributes]::PreserveSig)
$nativeType = $typeBuilder.CreateType()
$buffer = [Runtime.InteropServices.Marshal]::AllocHGlobal(128)
try {
    $returnValue = [byte]$nativeType.GetMethod('GetPwrCapabilities').Invoke($null, [object[]]@($buffer))
    if ($returnValue -eq 0) { throw 'GetPwrCapabilities failed' }
    $bytes = 0..31 | ForEach-Object { [Runtime.InteropServices.Marshal]::ReadByte($buffer, $_) }
    [pscustomobject]@{ ReturnValue = $returnValue; AoAc20 = $bytes[20]; Byte25 = $bytes[25]; Prefix = ($bytes -join ',') } | Format-List
}
finally {
    [Runtime.InteropServices.Marshal]::FreeHGlobal($buffer)
}
