{-# LANGUAGE GADTSyntax #-}
{-# LANGUAGE MagicHash #-}
{-# LANGUAGE UnliftedNewtypes #-}
{-# LANGUAGE UnboxedTuples #-}
{-# LANGUAGE UnboxedSums #-}
{-# LANGUAGE TypeFamilies #-}

import System.IO (print)
import GHC.Exts (Int#)
import GHC.Types
import Data.Coerce (coerce)

main :: IO ()
main = do
  print (I# (coerce (Foo 5#)))

newtype Foo = Foo Int#
