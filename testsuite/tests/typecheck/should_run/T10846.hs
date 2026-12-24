{-# LANGUAGE PartialTypeSignatures #-}

module Main where

import Control.Monad ((>>))

import Data.List (map)
import Data.Tuple (snd)
import Data.Function (($), (.))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import GHC.Stack

f1 :: HasCallStack => String
f1 = show $ map (srcLocStartLine . snd) $ getCallStack callStack

f2 :: HasCallStack => _
f2 = show $ map (srcLocStartLine . snd) $ getCallStack callStack

f3 :: (HasCallStack, _) => String
f3 = show $ map (srcLocStartLine . snd) $ getCallStack callStack

main :: IO ()
main = do
  putStrLn f1
  putStrLn f2
  putStrLn f3
