module T22715_2 where

import Prelude

import T22715_2a

debugTerminalKeys :: (forall m. CommandMonad m => m Char) -> Input IO Char
debugTerminalKeys eval = runIdT eval
