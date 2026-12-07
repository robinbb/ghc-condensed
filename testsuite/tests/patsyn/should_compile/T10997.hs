{-# OPTIONS_GHC -Wno-gadt-mono-local-binds #-}
module T10997 where

import Data.String (String)

import T10997a
import Prelude (error)

foo :: Exp a -> String
foo Tru = "True"
foo _ = error "foo: unexpected argument"
