{-# LANGUAGE TemplateHaskell #-}
module T15471 where

import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Control.Monad (Monad((>>)))
import System.IO (print)
import Prelude (Integer)

import T15471A


qux :: Integer -> Integer
qux = $$(test_foo)

bar y = $$(list_foo [|| y ||] )

main = print (qux 5) >> print (bar True)
