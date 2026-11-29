module T24770 where

import Control.Monad (Monad((>>)))
import System.IO (getLine)

foo = getLine >> getLine
