{-# LANGUAGE MagicHash #-}
-- tests that expFloat# works (had linking problems on Windows)

import System.IO (print)
import GHC.Exts

main = do
  print (F# (expFloat# 3.45#))
