module Main where

import Data.Function (($))
import Data.Eq (Eq((==)))
import System.IO (print)

import Data.Typeable

data A = A

main = print $ typeRep (Proxy :: Proxy A) == typeRep (Proxy :: Proxy 'A)
