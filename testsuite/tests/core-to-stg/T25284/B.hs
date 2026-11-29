{-# OPTIONS_GHC -fno-spec-eval-dictfun #-}
module B (testX) where

import Data.Int (Int)
import Text.Show (Show)
import System.IO (IO)

import qualified Cls

-- this creates the big dictionary lazily
testX :: (Show a, Cls.HasConst a) => a -> Int -> IO ()
testX a b = Cls.printConst a b
