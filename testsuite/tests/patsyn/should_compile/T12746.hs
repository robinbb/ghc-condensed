module T12746 where

import Prelude

import T12746A

foo a = case a of
        Foo -> True
        _ -> False
