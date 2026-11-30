module Test.Framework.Runners.Console.Utilities (
        hideCursorDuring
    ) where

import Data.Function (const)
import Control.Monad (Monad((>>)))
import System.IO (IO)

import System.Console.ANSI ( hideCursor, showCursor )
import System.IO ( hFlush, stdout )

import Control.Exception (bracket)


hideCursorDuring :: IO a -> IO a
hideCursorDuring action = bracket hideCursor (const (showCursor >> hFlush stdout)) (const action)
