module Main( main ) where
import Text.Show (Show(show))
import System.IO (putStrLn)
-- This one crashed Hugs98

data X = X | X :\ X  deriving Show

main = putStrLn (show (X :\ X))
