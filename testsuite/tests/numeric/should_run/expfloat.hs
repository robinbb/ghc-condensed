{-# LANGUAGE MagicHash #-}
-- tests that expFloat# works (had linking problems on Windows)

import Prelude
import GHC.Exts

main = do
  print (F# (expFloat# 3.45#))
