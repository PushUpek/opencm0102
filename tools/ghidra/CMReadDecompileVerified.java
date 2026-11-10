import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.DecompInterface;
import ghidra.program.model.listing.Function;

/** Read-only target verification and decompilation; never edits the program. */
public class CMReadDecompileVerified extends GhidraScript {
 public void run() throws Exception {
  String expected="0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86";
  String actual=currentProgram.getExecutableSHA256();
  if(!expected.equalsIgnoreCase(actual) || currentProgram.getImageBase().getOffset()!=0x400000L)
   throw new Exception("Unexpected target: "+actual+" base="+currentProgram.getImageBase());
  println("VERIFIED "+currentProgram.getName()+" SHA256="+actual);
  DecompInterface decompiler=new DecompInterface();
  try {
   if(!decompiler.openProgram(currentProgram))throw new Exception(decompiler.getLastMessage());
   for(String address:getScriptArgs()) {
    Function function=currentProgram.getFunctionManager().getFunctionAt(toAddr(address));
    if(function==null)throw new Exception("No function at "+address);
    var result=decompiler.decompileFunction(function,90,monitor);
    if(!result.decompileCompleted() || result.getDecompiledFunction()==null)
     throw new Exception(result.getErrorMessage());
    println("FUNCTION "+address);println(result.getDecompiledFunction().getC());
   }
  } finally {decompiler.dispose();}
 }
}
