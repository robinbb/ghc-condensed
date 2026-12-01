{-# LANGUAGE MagicHash #-}

import Data.Eq (Eq((==)))
import System.IO (print)
import T9577_A

import GHC.Exts (Ptr(..))

main = print (foo == Ptr "foo"#)
