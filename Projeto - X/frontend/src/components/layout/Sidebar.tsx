import React from 'react';
import { Link } from 'react-router-dom';

const Sidebar = () => {
  return (
    <div className="w-64 bg-white border-r border-gray-200 min-h-screen">
      <div className="p-6">
        <h2 className="text-xl font-bold text-gray-800 mb-6">Navigation</h2>
        <nav className="space-y-2">
          <Link to="/" className="block px-4 py-2 text-gray-700 hover:bg-gray-100 rounded">
            Dashboard
          </Link>
          <Link to="/servers" className="block px-4 py-2 text-gray-700 hover:bg-gray-100 rounded">
            Servers
          </Link>
        </nav>
      </div>
    </div>
  );
};

export default Sidebar;