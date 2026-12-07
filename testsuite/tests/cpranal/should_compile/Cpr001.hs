module Cpr001
    (intpInstr) where

import Cpr001_imp
import Prelude (error)

-- -------------------------------------------------------------------

intpInstr       :: Instr -> MST ()

intpInstr (SysCall "exit")
    = setMTerminated

intpInstr (SysCall call)
    = setMSvc call
intpInstr _ = error "intpInstr: unexpected argument"

-- -------------------------------------------------------------------
