import Control.Monad ((>>))
import Control.Monad (Monad((>>=)))
import System.IO

file = "readwrite003.txt"

main = do
  writeFile file "ab\ncd\nef\ngh"
  h <- openFile file ReadWriteMode
  _ <- hGetLine h
  hPutStrLn h "yz"
  hClose h
  h' <- openBinaryFile file ReadMode
  hSetNewlineMode stdout noNewlineTranslation
  hGetContents h' >>= putStr
