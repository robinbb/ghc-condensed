-- Test for trac #2937


module Tc245 where

import Prelude

import Tc245_A

instance Foo Int where
    data Bar Int _ where
        Baz :: Bar Int String
