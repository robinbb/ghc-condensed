{-# LANGUAGE OverloadedStrings #-}

module T27124a where

import Data.Eq ((==))
import Control.Monad ((>>))
import Data.String (fromString)

import Data.Bool (Bool(False, True))
import Data.Function ((.))
import Data.Eq (Eq)
import Data.String (String)
import Text.Show (Show)
import System.IO (IO, print)

import Data.String (IsString(..))

newtype Wrap a = Wrap a deriving (Eq, Show)

instance IsString a => IsString (Wrap a) where
  fromString = Wrap . fromString

instance {-# INCOHERENT #-} IsString (Wrap Bool) where
  fromString _ = Wrap False

f :: (Eq a, IsString a) => Wrap a -> Bool
f "hello" = True
f _       = False

main :: IO ()
main = do
  print (f (Wrap ("hello" :: String)))
  print (f (Wrap ("world" :: String)))
