{-# LANGUAGE CPP #-}
module Test.Hspec.Core.Compat (
  module Imports
, module Test.Hspec.Core.Compat
, Typeable
) where

import           Control.Exception as Imports
import           Control.Arrow as Imports ((>>>), (&&&), first, second)
import           Control.Applicative as Imports
import           Control.Monad as Imports hiding (
    mapM
  , mapM_
  , forM
  , forM_
  , msum
  , sequence
  , sequence_
  )
import           Data.Maybe as Imports
import           Data.Foldable as Imports
import           GHC.Stack as Imports (HasCallStack, withFrozenCallStack)

import           System.IO
import           System.Exit
import           System.Environment

import           Data.Functor as Imports ((<&>))

import           Data.Traversable as Imports
import           Data.Monoid as Imports hiding (First)
import           Data.List as Imports (
    stripPrefix
  , isPrefixOf
  , isInfixOf
  , isSuffixOf
  , intercalate
  , inits
  , tails
  , sortBy
  , sortOn
  )

import           Prelude as Imports hiding (
    all
  , and
  , any
  , concat
  , concatMap
  , elem
  , foldl
  , foldl1
  , foldr
  , foldr1
  , mapM
  , mapM_
  , maximum
  , minimum
  , notElem
  , or
  , product
  , sequence
  , sequence_
  , sum
  , length
  , null
  )

import           Data.Typeable
import           Data.IORef as Imports

import           GHC.ResponseFile as Imports (unescapeArgs)

import           Text.Read as Imports (readMaybe)
import           System.Environment as Imports (lookupEnv)


import           Data.Bool as Imports (bool)

import           Control.Concurrent

import           GHC.IO.Exception

import           GHC.IORef as Imports (atomicSwapIORef)

atomicReadIORef :: IORef b -> IO b
atomicReadIORef ref = atomicModifyIORef' ref $ \ a -> (a, a)

isUnsupportedOperation :: IOError -> Bool
isUnsupportedOperation e = ioe_type e == UnsupportedOperation

showType :: Typeable a => a -> String
showType = show . typeRepTyCon . typeOf

getDefaultConcurrentJobs :: IO Int
getDefaultConcurrentJobs = getNumCapabilities

guarded :: Alternative m => (a -> Bool) -> a -> m a
guarded p a = if p a then pure a else empty


endsWith :: Eq a => [a] -> [a] -> Bool
endsWith = flip isSuffixOf

pass :: Applicative m => m ()
pass = pure ()

die :: String -> IO a
die err = do
  name <- getProgName
  hPutStrLn stderr $ name <> ": " <> err
  exitFailure


unicodeOutputSupported :: Handle -> IO Bool
unicodeOutputSupported _h = do
  (== Just "UTF-8") . fmap show <$> hGetEncoding _h
