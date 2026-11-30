
module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.List ((++))
import Data.Bool (Bool(False, True))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (putStrLn)

class C a where
  op :: (Show a, Show b) => a -> b -> String
        -- This class op has local quantification, but
        -- also adds a constraint on 'a'

instance C Bool where
  op x y = show x ++ " " ++ show y

main = do { putStrLn (op True 'x'); putStrLn (op False (3::Int)) }
