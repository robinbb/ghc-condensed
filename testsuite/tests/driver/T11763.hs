{-# LANGUAGE CPP #-}
import Prelude
main = do
#if !defined(VERSION_containers)
    putStrLn "OK"
#endif
