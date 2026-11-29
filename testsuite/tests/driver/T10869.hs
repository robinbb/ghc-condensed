{-# LANGUAGE CPP #-}

module T10869 where
import System.IO (IO)
import T10869A

main :: IO()
#if defined(__GLASGOW_HASKELL__)
main = writeMsg
#endif
