{-# LANGUAGE MagicHash #-}
-- !!! Negative unboxed literals, part 2

import Control.Monad ((>>))
import System.IO (print)
import GHC.Exts
import Prelude (error)

main = do
  --Newly implemented: don't parse this as subtraction (Prelude.-):
  print (I# (negateInt# -3#))
  print (F# (negateFloat# -3.0#))
  print (D# (negateDouble# -3.0##))
  --nor this as  let (-) f 1# = ...
  print (let { f -1# = True; f _ = error "f: unexpected argument" } in f (-1#))

