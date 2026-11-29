import Prelude  -- prelude-imports: no dump; list the names by hand
import System.Posix.Signals

main = putStrLn "Quitting..." >> raiseSignal sigSEGV
