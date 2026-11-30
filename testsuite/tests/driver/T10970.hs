{-# LANGUAGE CPP #-}
import Control.Monad ((>>))
import Data.List ((++))
import System.IO (putStrLn)
main = do
    putStrLn ("containers-" ++ VERSION_containers)
#if MIN_VERSION_base(3,0,0)
    putStrLn "OK"
#endif
