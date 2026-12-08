module Main where

import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)

import Data.List (all)
import Data.Maybe (Maybe(Just, Nothing))
import Data.Either (Either(Left, Right))
import Control.Monad (Monad(return))
import Data.Eq (Eq((==)))
import Text.Show (Show)
import System.IO (IO, putStr, putStrLn)
import Prelude (Num((+)), error)

import Control.Exception
import System.IO.Error

main = do
  ioTest
  errorTest
  noMethodTest
  patMatchTest
  guardTest

ioTest :: IO ()
ioTest = catchJust (\e -> if isUserError e then Just () else Nothing)
                   (ioError (userError "wibble"))
                   (\() -> putStrLn "user exception caught")

errorTest :: IO ()
errorTest = do r <- try (evaluate (1 + error "call to 'error'"))
               case r of
                   Left (ErrorCall _) -> putStrLn "error call caught"
                   Right _            -> error "help!"

instance (Show a, Eq a) => Num (Maybe a) where {}

noMethodTest :: IO ()
noMethodTest = do r <- try (evaluate (Just () + Just ()))
                  case r of
                      Left (NoMethodError err) -> putStrLn "no method error"
                      Right _                  -> error "help!"

-- A record update is the one match that may still fail at runtime
data R = R1 { fld :: () } | R2

patMatchTest :: IO ()
patMatchTest = catch (case test1 R2 of { R2 -> return (); R1 {} -> return () })
  (\ex -> case ex of
          PatternMatchFail err -> putStr err)

test1 = \r -> r { fld = () }

guardTest = catch (case test2 of { R2 -> return (); R1 {} -> return () })
                  (\ex -> case ex of
                          PatternMatchFail err -> putStr err)

test2 = (\r -> r { fld = () }) (if all (==0) [1] then R1 { fld = () } else R2)

