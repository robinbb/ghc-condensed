{-# LANGUAGE CPP #-}
import Prelude (IO, String, putStrLn)

#if SHOULD_PASS
message :: String
message = "Hello!"
#endif

main :: IO ()
main = putStrLn message
