{-# LANGUAGE ImplicitParams #-}

-- Implicit parameters should not give rise to ambiguity.

module Main (main) where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.List (length)
import Data.Bool (Bool(False, True))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (putStrLn)
import Prelude (Num((+)))

foo :: (?x :: [a]) => Int -> String
foo n = show (n + length ?x)


main = do { putStrLn (let ?x = [True,False] in foo 3) ;
            putStrLn (let ?x = "fred"       in foo 4) }

