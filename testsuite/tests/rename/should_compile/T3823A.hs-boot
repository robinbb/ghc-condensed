module T3823A where

import Data.Bool (Bool)

data A = X { x :: Bool } | Y

y :: A -> A
