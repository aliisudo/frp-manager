"""Non-privileged tests. Does not install anything or open sockets."""
from pathlib import Path
import hashlib
import runpy
import unittest

root=Path(__file__).resolve().parents[1]
mod=runpy.run_path(str(root/'frp-manager'))
generate=mod['generator']

class Check(unittest.TestCase):
    def test_digest(self):
        self.assertIn(hashlib.sha256((root/'frp-manager').read_bytes()).hexdigest(),
                      (root/'frp-setup.sh').read_text())
        for arch,digest in mod['SHA'].items():
            self.assertIn(digest+'  frp_'+mod['CORE']+'_linux_'+arch+'.tar.gz',
                          (root/'core/SHA256SUMS').read_text())

    def test_inputs(self):
        for value in ('0','65536','-1','1,1','20-1','1,2-3,3','1\n[[proxies]]'):
            with self.assertRaises(ValueError):
                mod['ports'](value)
        for key in ('server:../foo','server:x.y','client:a/s','abc:foo','server:'):
            with self.assertRaises(ValueError):
                mod['instance'](key)
        for token in ('short','x'*18+'\n','a'*16+'{{'):
            with self.assertRaises(ValueError):
                generate('server','127.0.0.1',7000,'tcp',False,token)
        self.assertEqual(mod['ports']('22, 8000-8005'),'22,8000-8005')

    def test_protocols(self):
        for p in mod['PROTOCOLS']:
            srv=generate('server','::1',7000,p,False,'x'*32)
            cli=generate('client','::1',7000,p,False,'x'*32,'8080,9090-9092')
            self.assertIn(b'transport.tls.force = true',srv)
            self.assertIn(b'transport.tls.enable = true',cli)
            for cfg in [srv,cli]:
                self.assertIn(b'transport.tcpMux = '+(b'true' if p=='kcp' else b'false'),cfg)

if __name__=='__main__':
    unittest.main()
