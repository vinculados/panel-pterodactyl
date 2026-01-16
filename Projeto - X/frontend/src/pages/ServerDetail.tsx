import React from 'react';
import { useParams } from 'react-router-dom';

const ServerDetail = () => {
  const { id } = useParams();
  
  return (
    <div>
      <h1 className="text-3xl font-bold text-gray-800 mb-6">Server Details</h1>
      <div className="bg-white rounded-lg shadow p-6">
        <p className="text-gray-600">Server ID: {id}</p>
        <p className="text-gray-500 mt-4">Server details will be displayed here.</p>
      </div>
    </div>
  );
};

export default ServerDetail;