module T7851 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import System.IO (print)

import Control.Monad.Trans.State

bar = do print
         print "Hello"
