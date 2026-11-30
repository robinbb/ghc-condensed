module Main where
import Prelude (fromInteger)
import Control.Monad (Monad((>>)))
import Prelude (error)
import Control.Concurrent
import Control.Exception

main = forkIO (error "Successful exception") >> threadDelay 100000
