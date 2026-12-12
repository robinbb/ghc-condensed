-- !!! checking that special ids are correctly handled.
module ShouldCompile where
import qualified Data.List.NonEmpty as NE
import Prelude (maybe, error)


as :: [as]
as = [maybe (error "head: empty list") NE.head (NE.nonEmpty as)]

qualified :: [qualified]
qualified = [maybe (error "head: empty list") NE.head (NE.nonEmpty qualified)]

hiding :: [hiding]
hiding = [maybe (error "head: empty list") NE.head (NE.nonEmpty hiding)]

export :: [export]
export = [maybe (error "head: empty list") NE.head (NE.nonEmpty export)]

label :: [label]
label = [maybe (error "head: empty list") NE.head (NE.nonEmpty label)]

dynamic :: [dynamic]
dynamic = [maybe (error "head: empty list") NE.head (NE.nonEmpty dynamic)]

unsafe :: [unsafe]
unsafe = [maybe (error "head: empty list") NE.head (NE.nonEmpty unsafe)]

interruptible :: [interruptible]
interruptible = [maybe (error "head: empty list") NE.head (NE.nonEmpty interruptible)]

stdcall :: [stdcall]
stdcall = [maybe (error "head: empty list") NE.head (NE.nonEmpty stdcall)]

ccall :: [ccall]
ccall = [maybe (error "head: empty list") NE.head (NE.nonEmpty ccall)]

