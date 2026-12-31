module Main where
import Prelude
import Control.Concurrent

main = forkIO (error "Successful exception") >> threadDelay 100000
