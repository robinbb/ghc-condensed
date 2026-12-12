-- This one elicited a bug in the simplifier
-- that produces a Lint out-of-scope error

module T4345 where

import Control.Monad ((>>=))

import Data.Maybe (Maybe(Nothing))
import Data.Bool (Bool(False, True))
import Control.Monad (Monad(return))
import System.IO (IO)
import Prelude (error, undefined)

isNull :: IO Bool
isNull = error "urk"

wrapMatchAll :: IO (Maybe ())
wrapMatchAll = do
   _ <- undefined
   let loop True = do _ <- isNull
                      return Nothing
       loop False = loop False
   _ <- undefined
   loop undefined
