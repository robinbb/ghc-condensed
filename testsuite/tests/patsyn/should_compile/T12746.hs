module T12746 where

import Data.Bool (Bool(False, True))

import T12746A

foo a = case a of
        Foo -> True
        _ -> False
