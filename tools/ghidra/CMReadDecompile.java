import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.DecompInterface;
import ghidra.program.model.listing.Function;
public class CMReadDecompile extends GhidraScript {
 public void run() throws Exception {
  DecompInterface d=new DecompInterface();
  try { if(!d.openProgram(currentProgram))throw new Exception(d.getLastMessage());
   for(String a:getScriptArgs()) {Function f=currentProgram.getFunctionManager().getFunctionAt(toAddr(a));
    if(f==null){println("NO FUNCTION "+a);continue;}
    println("FUNCTION "+a);println(d.decompileFunction(f,45,monitor).getDecompiledFunction().getC());
   }
  } finally {d.dispose();}
 }
}
