{-# OPTIONS_GHC -fno-full-laziness #-}

module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.List (elem, filter)
import Data.Bool (Bool, otherwise)
import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Prelude (Num((-)))

import Control.Monad (unless)
import Data.Time.Clock
import System.IO

data AppState = AppState [Int]

cycleState :: [Int] -> [Int]
cycleState w =  filter (check w) w

check :: [Int] -> Int -> Bool
check world pos = pos `elem` world

initialSet :: [Int]
initialSet = [1]

main :: IO ()
main = appLoop 24 (AppState initialSet)

appLoop :: Int -> AppState -> IO ()
appLoop n s
  | n == 0 = return ()
  | otherwise = do let AppState state = s
                   print state
                   appLoop (n-1) $ AppState (cycleState state)

