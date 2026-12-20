module Distribution.Compat.Binary
  ( decodeOrFailIO
  , decodeFileOrFail'
  , module Data.Binary
  ) where

import Data.Either (Either(Left, Right), either)
import Data.Tuple (snd)
import Data.Function (($), (.))
import Data.Functor (Functor(fmap))
import Control.Monad (Monad(return))
import Data.String (String)
import System.IO (FilePath, IO)

import Control.Exception (ErrorCall (..), catch, evaluate)
import Data.ByteString.Lazy (ByteString)
import Data.Functor ((<&>))

import Data.Binary

-- | Lazily reconstruct a value previously written to a file.
decodeFileOrFail' :: Binary a => FilePath -> IO (Either String a)
decodeFileOrFail' f = either (Left . snd) Right `fmap` decodeFileOrFail f

decodeOrFailIO :: Binary a => ByteString -> IO (Either String a)
decodeOrFailIO bs =
  catch (evaluate (decode bs) <&> Right) handler
  where
    handler (ErrorCall str) = return $ Left str
