{-# LANGUAGE PartialTypeSignatures #-}

module Main where

import Prelude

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
