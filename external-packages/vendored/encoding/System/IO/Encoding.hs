{-# LANGUAGE CPP                      #-}
{-# LANGUAGE ForeignFunctionInterface #-}
{- | This module provides a replacement for the normal (unicode unaware) IO functions of haskell.
     Each function takes the encoding as its first argument.
     For example, consider the following simple echo program:

     > main = do
     >   str <- getContents
     >   putStr str

     To make this program process UTF-8 data, change the program to:

     > import Prelude hiding (getContents,putStr)
     > import System.IO.Encoding
     > import Data.Encoding.UTF8
     >
     > main = do
     >   str <- getContents UTF8
     >   putStr UTF8 str

     Or, if you want to use the standard system encoding:

     > import Prelude hiding (getContents,putStr)
     > import System.IO.Encoding
     >
     > main = do
     >   Just e <- getSystemEncoding
     >   str <- getContents e
     >   putStr e str
 -}
module System.IO.Encoding
    (getSystemEncoding
    ,getContents
    ,putStr
    ,putStrLn
    ,hPutStr
    ,hPutStrLn
    ,hGetContents
    ,readFile
    ,writeFile
    ,appendFile
    ,getChar
    ,hGetChar
    ,getLine
    ,hGetLine
    ,putChar
    ,hPutChar
    ,interact
    ,print
    ,hPrint) where

import           Foreign.C.String

import           Control.Monad.Reader (runReaderT)
import qualified Data.ByteString      as BS
import qualified Data.ByteString.Lazy as LBS
import           Data.Encoding
import           Prelude              hiding (appendFile, getChar, getContents,
                                       getLine, interact, print, putChar,
                                       putStr, putStrLn, readFile, writeFile)
import           System.IO            (Handle, stdin, stdout)

-- | Like the normal 'System.IO.hGetContents', but decodes the input using an
--   encoding.
hGetContents :: Encoding e => e -> Handle -> IO String
hGetContents enc h = do
        str <- LBS.hGetContents h
        return $ decodeLazyByteString enc str

getContents :: Encoding e => e -> IO String
getContents enc = do
    str <- LBS.getContents
    return $ decodeLazyByteString enc str

putStr :: Encoding e => e -> String -> IO ()
putStr enc = hPutStr enc stdout

putStrLn :: Encoding e => e -> String -> IO ()
putStrLn enc = hPutStrLn enc stdout

-- | Like the normal 'System.IO.hPutStr', but encodes the output using an
--   encoding.
hPutStr :: Encoding e => e -> Handle -> String -> IO ()
hPutStr enc h str = LBS.hPut h (encodeLazyByteString enc str)

hPutStrLn :: Encoding e => e -> Handle -> String -> IO ()
hPutStrLn enc h str = do
    LBS.hPut h (encodeLazyByteString enc str)
    LBS.hPut h (encodeLazyByteString enc "\n")

print :: (Encoding e,Show a) => e -> a -> IO ()
print enc = hPrint enc stdout

hPrint :: (Encoding e,Show a) => e -> Handle -> a -> IO ()
hPrint enc h x = hPutStrLn enc h (show x)

readFile :: Encoding e => e -> FilePath -> IO String
readFile enc fn = LBS.readFile fn >>= return . (decodeLazyByteString enc)

writeFile :: Encoding e => e -> FilePath -> String -> IO ()
writeFile enc fn str = LBS.writeFile fn $ encodeLazyByteString enc str

appendFile :: Encoding e => e -> FilePath -> String -> IO ()
appendFile enc fn str = LBS.appendFile fn $ encodeLazyByteString enc str

getChar :: Encoding e => e -> IO Char
getChar enc = hGetChar enc stdin

hGetChar :: Encoding e => e -> Handle -> IO Char
hGetChar enc h = runReaderT (decodeChar enc) h

getLine :: Encoding e => e -> IO String
getLine enc = hGetLine enc stdin

hGetLine :: Encoding e => e -> Handle -> IO String
hGetLine enc h = do
  line <- BS.hGetLine h
  return $ decodeStrictByteString enc line

putChar :: Encoding e => e -> Char -> IO ()
putChar enc = hPutChar enc stdout

hPutChar :: Encoding e => e -> Handle -> Char -> IO ()
hPutChar enc h c = runReaderT (encodeChar enc c) h

interact :: Encoding e => e -> (String -> String) -> IO ()
interact enc f = do
  line <- hGetLine enc stdin
  hPutStrLn enc stdout (f line)

#ifndef mingw32_HOST_OS
foreign import ccall "system_encoding.h get_system_encoding"
        get_system_encoding :: IO CString
#endif

-- | On unix machines, returns the system's currently configured text encoding,
-- or Nothing if there was an error. On Windows, currently always returns Nothing.
getSystemEncoding :: IO (Maybe DynEncoding)
getSystemEncoding = do
#ifndef mingw32_HOST_OS
  enc <- get_system_encoding
  str <- peekCString enc
  return $ encodingFromStringExplicit str
#else
  return Nothing
#endif
