import json
from odoo import http
from odoo.http import request

class AuthAPI(http.Controller):
    @http.route('/api/v1/auth/login', type='json', auth='none', methods=['POST'], csrf=False)
    def login(self, **kw):
        data = request.jsonrequest
        db = data.get('db')
        login = data.get('login')
        password = data.get('password')
        
        try:
            uid = request.session.authenticate(db, login, password)
            if uid:
                user = request.env['res.users'].sudo().browse(uid)
                return {
                    'status': 'success',
                    'session_id': request.session.sid,
                    'user': {
                        'id': user.id,
                        'name': user.name,
                        'email': user.email
                    },
                    'active_modules': {
                        'catalog': True,
                        'customers': True,
                        'visits': True,
                        'orders': True,
                        'payments': True
                    }
                }
        except Exception as e:
            return {'status': 'error', 'message': str(e)}
        
        return {'status': 'error', 'message': 'Credenciales inválidas'}
