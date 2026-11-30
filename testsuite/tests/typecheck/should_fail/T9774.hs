module T9774 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool(True))
import System.IO (putStrLn)

import Control.Exception

foo = putStrLn (assert True 'a')
