
module Dep1 where

import Data.Bool (Bool(True))
import Data.Int (Int)

import Data.Kind

data Proxy k (a :: k) = P

x :: Proxy Type Int
x = P

y :: Proxy Bool True
y = P
