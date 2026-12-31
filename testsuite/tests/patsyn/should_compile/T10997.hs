module T10997 where

import Prelude

import T10997a

foo :: Exp a -> String
foo Tru = "True"
foo _ = error "foo: unexpected argument"
