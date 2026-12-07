module Main where
import Control.Monad ((>>))
import Control.Monad (Monad(return))
import System.IO (IO)
import Prelude (error)
import Language.Haskell.TH.Syntax

t1 = case mkName "^.." of
    Name (OccName ".")  (NameQ (ModName "^")) -> error "bug0"
    Name (OccName "^..") NameS                -> return ()
    _ -> error "t1: unexpected value"

t2 = case mkName "Control.Lens.^.." of
    Name (OccName ".")  (NameQ (ModName "Control.Lens.^")) -> error "bug1"
    Name (OccName "^..") (NameQ (ModName "Control.Lens")) -> return ()
    _ -> error "t2: unexpected value"

t3 = case mkName "Data.Bits..&." of
    Name (OccName ".&.") (NameQ (ModName "Data.Bits")) -> return ()
    _ -> error "t3: unexpected value"

t4 = case mkName "abcde" of
    Name (OccName "abcde") NameS -> return ()
    _ -> error "t4: unexpected value"

main :: IO ()
main = do t1; t2; t3; t4
