{-# LANGUAGE MagicHash #-}

import Prelude
import T9577_A

import GHC.Exts (Ptr(..))

main = print (foo == Ptr "foo"#)
