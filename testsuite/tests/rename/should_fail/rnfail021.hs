-- !!! Qualified names in binding positions are rejected

module Foo where

import Prelude

(Baz.f, x) = True

