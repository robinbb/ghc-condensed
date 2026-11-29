
{-# LANGUAGE DoAndIfThenElse #-}

module DoAndIfThenElse where

import Data.Bool (Bool(True))
import Control.Monad (Monad(return))
import System.IO (IO)

foo :: IO ()
foo = do if True
         then return ()
         else return ()
