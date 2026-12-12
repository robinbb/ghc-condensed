module Aws.Network where

import Control.Monad ((>>))
import Data.String (fromString)
import Prelude (fromInteger, error)

import Data.Bool (Bool(False))
import Data.Function ((.))
import Data.Functor (Functor(fmap))
import Control.Monad (Monad(return, (>>=)))
import Data.String (String)
import System.IO (IO)

import Data.Maybe
import Control.Exception
import Network.BSD (getProtocolNumber)
import Network.Socket
import System.Timeout
import qualified Data.List.NonEmpty as NE

-- Make a good guess if a host is reachable.
hostAvailable :: String -> IO Bool
hostAvailable h = do
  sock <- getProtocolNumber "tcp" >>= socket AF_INET Stream
  addr <- (addrAddress . (maybe (error "head: empty list") NE.head . NE.nonEmpty)) `fmap` getAddrInfo (Just (defaultHints { addrFlags = [ AI_PASSIVE ] } )) (Just h) (Just "80")
  case addr of
    remote@(SockAddrInet _ _) -> do
      v <- catch (timeout 100000 (connect sock remote) >>= return . isJust)
                 (\(_ :: SomeException) -> return False)
      close sock
      return v
    _ -> return False
