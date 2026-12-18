{-# LANGUAGE CPP #-}

-- | A module for containing some CPPed code, due to:
--
-- https://github.com/yesodweb/wai/issues/192
module Network.Wai.Middleware.RequestLogger.Internal (
    getDateGetter,
    logToByteString,
) where

import Control.Monad ((>>=))

import Control.Monad (Monad(return))
import System.IO (IO)

import Data.ByteString (ByteString)
import Network.Wai.Logger (clockDateCacher)
import System.Log.FastLogger (LogStr, fromLogStr)

logToByteString :: LogStr -> ByteString
logToByteString = fromLogStr

getDateGetter
    :: IO ()
    -- ^ flusher
    -> IO (IO ByteString)
getDateGetter _ = do
    (getter, _) <- clockDateCacher
    return getter
