{-# OPTIONS_GHC -dcore-lint #-}
module Main where

import Data.Eq ((==))
import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Function (id, ($))
import Data.Int (Int)
import System.IO (IO, putStrLn)
import Prelude (Num((-)))

import GHC.Stack

f0 = putStrLn $ prettyCallStack callStack
     -- should be empty

f1 :: HasCallStack => IO ()
f1 = putStrLn $ prettyCallStack callStack
     -- should show the location of f1's call-site

f3 :: (HasCallStack => () -> IO ()) -> IO ()
f3 x = x ()
       -- the call-site for the functional argument should be added to the
       -- stack..

f4 :: HasCallStack => (HasCallStack => () -> IO ()) -> IO ()
f4 x = x ()
       -- as should the call-site for f4 itself

f6 :: HasCallStack => Int -> IO ()
f6 0 = putStrLn $ prettyCallStack callStack
f6 n = f6 (n-1)
       -- recursive functions add a SrcLoc for each recursive call

f7 :: IO ()
f7 = putStrLn (prettyCallStack $ id (\_ -> callStack) ())
       -- shouldn't crash. See #14043.

main :: IO ()
main = do f0
          f1
          f3 (\ () -> putStrLn $ prettyCallStack callStack)
          f4 (\ () -> putStrLn $ prettyCallStack callStack)
          f6 5
          f7
