#!/bin/sh
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import System.IO (IO)
echo add-on: $0
echo args: $@
