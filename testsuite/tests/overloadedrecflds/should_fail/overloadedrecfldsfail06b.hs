-- Check that ambiguous record updates are reported in the presence of
-- duplicate record fields: every import here is used, so the typechecker
-- is reached (an unused import is an error that stops the module before
-- it), and each update follows a match on its constructor, so the
-- desugarer reports no non-exhaustive update beside the warnings

{-# OPTIONS_GHC -Werror #-}

import Control.Monad ((>>))
import Prelude (fromInteger)
import Prelude (error)
import Data.Bool (Bool(True))
import System.IO (print)
import OverloadedRecFldsFail06_A (U(MkU, x, y), V(MkV, MkV2, x, y), u, getY)
import qualified OverloadedRecFldsFail06_A as P (V(x))

v = MkV2 True

main = do print (case u of { r@MkU{} -> r { x = True } :: U
                           ; _ -> error "main: unexpected value" })
          print ((\case MkV2{y=y} -> y
                        _ -> error "main: unexpected value") v)
          print (case v of { r@MkV{} -> getY (r { P.x = 3 })
                           ; _ -> error "main: unexpected value" })
          print ((\case MkU{y=yu} -> yu
                        _ -> error "print: unexpected value") u)
          print ((\case MkV{x=xv} -> xv
                        _ -> error "print: unexpected value") (MkV 1))
