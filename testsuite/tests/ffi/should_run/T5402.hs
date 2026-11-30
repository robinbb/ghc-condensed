module Test where
import Prelude (fromInteger)
import System.IO (IO)
import System.Exit
foreign export ccall hsmain :: IO ()
hsmain = exitWith (ExitFailure 42)
