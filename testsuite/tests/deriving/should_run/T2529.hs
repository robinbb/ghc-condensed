-- #2529
-- The example below successfully performed the {{{show}}}, but {{{reads}}}
-- returns an empty list. It fails in both GHCi and GHC. It succeeds if you
-- replaces the infix symbol with a name.

module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Int (Int)
import Data.String (String)
import Text.Read (Read, reads)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

data A = (:<>:) { x :: Int, y :: Int } deriving (Read, Show)

t :: A
t = 1 :<>: 2

s :: String
s = show t

r :: [(A,String)]
r = reads s

main :: IO ()
main = do putStrLn s
          putStrLn (show r)
