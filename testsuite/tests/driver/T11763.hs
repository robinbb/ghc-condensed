{-# LANGUAGE CPP #-}
import System.IO (putStrLn)
main = do
#if !defined(VERSION_containers)
    putStrLn "OK"
#endif
