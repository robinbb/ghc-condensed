-- demonstrates a bug in mulIntMayOflo in GHC 6.5 on 64-bit arches
-- (trac #867).
-- It thought it could represent 3049800625 * 3049800625 in an I#.

import Prelude (fromInteger)
import System.IO (IO, print)
import Prelude (Integer, Num((*)))
i :: Integer
i = 3049800625

main :: IO ()
main = print (i * i)

