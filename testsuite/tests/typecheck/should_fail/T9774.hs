module T9774 where

import Prelude

import Control.Exception

foo = putStrLn (assert True 'a')
