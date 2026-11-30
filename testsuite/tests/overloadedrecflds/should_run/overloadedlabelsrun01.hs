-- Basic tests of overloaded labels

{-# LANGUAGE OverloadedLabels
  #-}

import Control.Monad ((>>))
import Data.Bool (Bool(False, True))
import System.IO (print)
import GHC.OverloadedLabels

instance IsLabel "true" Bool where
  fromLabel = True

instance IsLabel "false" Bool where
  fromLabel = False

a :: IsLabel "true" t => t
a = #true

b = #false

c :: Bool
c = #true

main = do print (a :: Bool)
          print (b :: Bool)
          print c
