-- !!! Qualified names in binding positions are rejected

module Foo where

import Data.Eq (Eq)

(Baz.f, x) = True

